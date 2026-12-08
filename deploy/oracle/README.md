# Naw Tin server on an Oracle Cloud VM

The app only connects over `wss://` (encrypted), so the server needs a host name
with a certificate. Caddy handles the certificate. Commands below are for an
Ubuntu image.

## 1. Open ports 80 and 443

In the Oracle console: your instance > subnet > Security List > Add Ingress
Rules: source `0.0.0.0/0`, TCP, destination ports `80` and `443`.

Then on the VM:

    sudo iptables -I INPUT -p tcp -m multiport --dports 80,443 -j ACCEPT
    sudo netfilter-persistent save

## 2. Pick a host name

- No domain: use your public IP with dashes plus `.sslip.io`.
  IP `140.238.10.20` becomes `140-238-10-20.sslip.io`.
- Or a free name from duckdns.org, or your own domain, pointed at the IP.

## 3. Upload the code

On your PC, in the project folder, make the bundle:

    tar -czf build/naw-tin-server.tar.gz --exclude=.dart_tool --exclude=build server packages/naw_tin_core deploy/oracle
    scp -i <your-key> build/naw-tin-server.tar.gz ubuntu@<ip>:~

## 4. Run it on the VM

    curl -fsSL https://get.docker.com | sudo sh
    mkdir -p nawtin && tar -xzf naw-tin-server.tar.gz -C nawtin
    cd nawtin/deploy/oracle
    echo "SITE_ADDRESS=<your host name>" > .env
    sudo docker compose up -d --build

On a 1 GB instance, add swap first if the build is killed:

    sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile
    sudo mkswap /swapfile && sudo swapon /swapfile

## 5. Check it

- `https://<host name>/healthz` in a browser answers `ok`.
- `sudo docker compose logs server` shows `auth.certs_ok`.
- Anonymous sign-in must be enabled in the Firebase console (project
  `nawtin-41c14`, Authentication > Sign-in method).

## 6. Point the app at it

In `release.json` set `"NAWTIN_SERVER": "wss://<host name>/ws"`, then:

    flutter build apk --release --dart-define-from-file=release.json

## Updating

Upload a new bundle, extract it over `~/nawtin`, and run
`sudo docker compose up -d --build` again. Games in progress are dropped.

Never set `NAWTIN_TEST_AUTH` on this server: it accepts fake sign-ins.
