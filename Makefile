REGISTRY ?= oci.badsysadm.local:80
AUTHORS ?= Egor Artemov <me@badsysadm.com>
KANIKO_IMAGE ?= $(REGISTRY)/system/kaniko:v1.25.16-slim
SKOPEO_CMD := skopeo copy --dest-tls-verify=false oci:.build/rootfs/kaniko/oci

FORCE:

hyperfine nnd binsider bats checksec binary-security-check: section = test
fsverity-utils: section = kernel
hyperfine: version ?= 2.0.0
nnd: version ?= 0.80
binsider: version ?= 0.3.2
bats: version ?= 1.14.0
checksec: version ?= 3.2.0
binary-security-check: version ?= 1.3.1
fsverity-utils: version ?= 1.7

debootstrap git m4 make autoconf automake ninja bison meson flex gettext patch libtool cmake devscripts debhelper equivs quilt lintian dpkg-cvecheck: section = dev
debootstrap: version ?= 1.0.145
git: version ?= 2.56.1
m4: version ?= 1.4.21
make: version ?= 4.4.1
autoconf: version ?= 2.73
automake: version ?= 1.19
ninja: version ?= 1.13.2
bison: version ?= 3.8.2
meson: version ?= 1.12.1
flex: version ?= 2.6.4
gettext: version ?= 1.0
patch: version ?= 2.8.1
libtool: version ?= 2.6.2
cmake: version ?= 4.5.1
devscripts: version ?= 2.26.13
debhelper: version ?= 14.5
equivs: version ?= 2.3.3
quilt: version ?= 0.69
lintian: version ?= 2.142.0
dpkg-cvecheck: version ?= 0.1.0

glibc dpkg apt openssh kmod systemd grub pam sudo logrotate rsyslog dbus shadow: section = system
glibc: version ?= 2.44
dpkg: version ?= 1.22.22
apt: version ?= 3.3.8
openssh: version ?= 10.5p1
kmod: version ?= 34.2
systemd: version ?= 262.2
grub: version ?= 2.14
pam: version ?= 1.7.2
sudo: version ?= 1.9.17p2
logrotate: version ?= 3.22.0
rsyslog: version ?= 8.2608.0
dbus: version ?= 1.16.2
shadow: version ?= 4.20.3
chrony: version ?= 4.9

libnftnl libmnl libgpg-error libgcrypt libassuan libksba npth libnfnetlink libnetfilter-log libnetfilter-queue liblz4 libxxhash libmaxminddb libbpf libcap-ng libnet libjansson libyaml libpcre2 libssh2 nghttp2 bzip2 libmd ncurses glib zlib libunwind: section = lib
libnftnl: version ?= 1.3.2
libmnl: version ?= 1.0.5
libgpg-error: version ?= 1.61
libgcrypt: version ?= 1.12.4
libassuan: version ?= 3.0.2
libksba: version ?= 1.8.1
npth: version ?= 1.8
libnfnetlink: version ?= 1.0.2
libnetfilter-log: version ?= 1.0.2
libnetfilter-queue: version ?= 1.0.5
liblz4: version ?= 1.10.0
libxxhash: version ?= 0.8.3
libmaxminddb: version ?= 1.14.1
libbpf: version ?= 1.8.0
libcap-ng: version ?= 0.8.5
libnet: version ?= 1.3
libjansson: version ?= 2.14.1
libyaml: version ?= 0.2.5
libpcre2: version ?= 10.49
libssh2: version ?= 1.11.1
nghttp2: version ?= 1.71.0
bzip2: version ?= 1.0.8
libmd: version ?= 1.3.0
ncurses: version ?= 6.6
glib: version ?= 2.91.0
zlib: version ?= 1.3.1
libunwind: version ?= 1.8.3
zstd: version ?= 1.6.0

nftables iproute2 chrony curl tcpdump ethtool socat: section = net
zot lldap buildbot: section = infra
silo: section = storage
angie radicale calino synapse: section = www
etcd: section = db
skopeo umoci: section = virt
nftables: version ?= 1.1.7
iproute2: version ?= 7.2.0
curl: version ?= 8.23.0
tcpdump: version ?= 4.99.7
ethtool: version ?= 7.2
socat: version ?= 1.8.1.3
zot: version ?= 2.1.23
silo: version ?= 2026-10-26T00-00-00Z
angie: version ?= 1.12.6
radicale: version ?= 3.9.0
calino: version ?= 0.42.0
synapse: version ?= 1.164.2
etcd: version ?= 3.7.4
skopeo: version ?= 1.24.1
umoci: version ?= 0.6.0

mailutils rss2email mcli: section = utils
mailutils: version ?= 3.21
rss2email: version ?= 3.14
mcli: version ?= 2026-10-26T00-00-00Z

bash dialog kbd console-setup nano: section = usr
mc htop: section = tui
bash: version ?= 5.3
dialog: version ?= 1.3-20260721
coreutils: version ?= 9.13
kbd: version ?= 2.10.0
console-setup: version ?= 1.249
nano: version ?= 9.2
mc: version ?= 4.8.33
htop: version ?= 3.5.3

tree zstd findutils diffutils grep jq which pciutils iputils xzutils util-linux tar sed gawk strace coreutils wipe dump net-tools elfutils binutils procps quota: section = utils
tree: version ?= 2.3.2
findutils: version ?= 4.11.0
diffutils: version ?= 3.12
grep: version ?= 3.12
jq: version ?= 1.8.2
which: version ?= 2.25
pciutils: version ?= 3.15.0
iputils: version ?= 20250605
xzutils: version ?= 5.8.5
util-linux: version ?= 2.42.2
tar: version ?= 1.35
sed: version ?= 4.9
gawk: version ?= 5.4.1
strace: version ?= 7.2
wipe: version ?= 0.24
dump: version ?= 0.4b56
net-tools: version ?= 2.10
elfutils: version ?= 0.196
binutils: version ?= 2.47
procps: version ?= 4.0.7
quota: version ?= 4.11
acl: version ?= 2.4.0

gnupg openssl krb5 gnutls aide acl polkit apparmor cracklib vault ots trivy suricata cosign ca-certificates audit: section = security
gnupg: version ?= 2.5.24
gnutls: version ?= 3.8.14
openssl: version ?= 3.6.5
ca-certificates: version ?= 2026-11-05
krb5: version ?= 1.22.2
aide: version ?= 0.19.4
audit: version ?= 4.2.1
trivy: version ?= 0.76.2
suricata: version ?= 8.0.8
cosign: version ?= 3.1.4
polkit: version ?= 127
apparmor: version ?= 4.1.8
cracklib: version ?= 2.10.3
vault: version ?= 2.2.1
ots: version ?= 1.23.1
lldap: version ?= 0.6.3
buildbot: version ?= 4.3.0

01-bs-stage0 02-bs-mes 03-bs-scheme-tools: section = bootstrap
04-bs-mescc 05-bs-tcc-0.9.26: section = bootstrap
06-bs-tcc-0.9.27-mes 07-bs-musl-1.2.5-tcc 08-bs-tcc-0.9.27-musl: section = bootstrap
09-bs-busybox 10-bs-binutils 11-bs-gmp: section = bootstrap
12-bs-mpfr 13-bs-mpc 14-bs-gcc-4.7.4: section = bootstrap
15-bs-musl-1.2.5-gcc 16-bs-gcc-9.5.0 17-bs-gcc-15.2.0: section = bootstrap

01-bs-stage0: version ?= 1.0
02-bs-mes: version ?= 0.28
03-bs-scheme-tools: version ?= 1.0
04-bs-mescc: version ?= 0.28
05-bs-tcc-0.9.26: version ?= 0.9.26
06-bs-tcc-0.9.27-mes: version ?= 0.9.27
07-bs-musl-1.2.5-tcc: version ?= 1.2.5
08-bs-tcc-0.9.27-musl: version ?= 0.9.27
09-bs-busybox: version ?= 1.36.1
10-bs-binutils: version ?= 2.30
11-bs-gmp: version ?= 6.2.1
12-bs-mpfr: version ?= 4.1.0
13-bs-mpc: version ?= 1.2.1
14-bs-gcc-4.7.4: version ?= 4.7.4
15-bs-musl-1.2.5-gcc: version ?= 1.2.5
16-bs-gcc-9.5.0: version ?= 9.5.0
17-bs-gcc-15.2.0: version ?= 15.2.0

bootstrap-1: section = distro
bootstrap-1: version ?= 1.0

include mk/core.mk
include mk/bs.mk
include mk/deps.mk
