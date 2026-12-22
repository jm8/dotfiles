{
  lib,
  pkgs,
  nix-pia-vpn,
  ...
}: let
  iface = "wg0";

  # Upstream fetches its auth token from the region's meta server
  # (/authv3/generateToken), which no longer responds. Swap in the endpoint
  # PIA's own manual-connections scripts use now. Both units share this block.
  # (Plain strings, not '' strings, so the leading indentation is kept verbatim.)
  oldTokenFetch = lib.concatStringsSep "\n" [
    "        tokenResponse=\"$(curl --no-progress-meter -m 5 \\"
    "          -u \"$PIA_USER:$PIA_PASS\" \\"
    "          --connect-to \"$meta_hostname::$meta_ip\" \\"
    "          --cacert \"\${cfg.certificateFile}\" \\"
    "          \"https://$meta_hostname/authv3/generateToken\" || true)\""
    "        if [ \"$(echo \"$tokenResponse\" | jq -r '.status' || true)\" != \"OK\" ]; then"
  ];
  newTokenFetch = lib.concatStringsSep "\n" [
    "        tokenResponse=\"$(curl --no-progress-meter -m 10 -X POST \\"
    "          --form-string \"username=$PIA_USER\" \\"
    "          --form-string \"password=$PIA_PASS\" \\"
    "          \"https://www.privateinternetaccess.com/api/client/v2/token\" || true)\""
    "        if [ -z \"$(echo \"$tokenResponse\" | jq -r '.token // empty' || true)\" ]; then"
  ];
  upstreamModule = builtins.readFile "${nix-pia-vpn}/nixos/modules/pia-vpn.nix";
  patchedModule =
    assert lib.assertMsg (lib.hasInfix oldTokenFetch upstreamModule)
    "nix-pia-vpn: token-fetch block changed upstream; revisit the patch in sys/pia.nix";
      builtins.toFile "pia-vpn.nix"
      (builtins.replaceStrings [oldTokenFetch] [newTokenFetch] upstreamModule);
in {
  imports = [patchedModule];

  services.pia-vpn = {
    enable = true;
    interface = iface;

    # PIA's CA cert, from https://github.com/pia-foss/manual-connections
    certificateFile = pkgs.fetchurl {
      url = "https://raw.githubusercontent.com/pia-foss/manual-connections/master/ca.rsa.4096.crt";
      hash = "sha256-Mumx0UM+qXYU8qFMbjWOP1fAVwzJ9rLugSaZumlsZqs=";
    };

    # Kept out of the nix store. Create it as root (chmod 600) with:
    #   PIA_USER=p1234567
    #   PIA_PASS=...
    environmentFile = "/etc/pia/credentials.env";

    # Empty = auto-pick the lowest-latency region that supports port forwarding.
    region = "";

    portForward = {
      enable = true;
      # Runs every ~15 min after the port is (re)bound; $port is the forwarded port.
      # Records the port for other services and opens it on the VPN interface only.
      script = ''
        echo "$port" > "$STATE_DIRECTORY/port"
        chmod 644 "$STATE_DIRECTORY/port"
        for proto in tcp udp; do
          ${pkgs.iptables}/bin/iptables -C nixos-fw -i ${iface} -p $proto --dport "$port" -j nixos-fw-accept 2>/dev/null \
            || ${pkgs.iptables}/bin/iptables -I nixos-fw -i ${iface} -p $proto --dport "$port" -j nixos-fw-accept
        done
      '';
    };
  };

  # The module turns on systemd-networkd alongside NetworkManager; keep NM off the
  # WireGuard link, and don't let networkd's wait-online stall boot (the module
  # waits on ${iface} itself).
  networking.networkmanager.unmanaged = ["interface-name:${iface}"];
  systemd.network.wait-online.enable = false;
}
