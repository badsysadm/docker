bootstrap:
	make bootstrap/debian/bootstrap.Dockerfile
	cp /etc/apt/sources.list .build/rootfs/etc/apt/sources.list.d/
	cp -rf /etc/apt/trusted.gpg.d/* .build/rootfs/etc/apt/trusted.gpg.d/
	systemd-run -t         -p RootDirectory=/root/git/docker/.build/rootfs         -p Environment=SSL_CERT_DIR=/kaniko/certs         -p BindReadOnlyPaths=/etc/resolv.conf         -p BindReadOnlyPaths=/etc/ssl/certs:/kaniko/certs         -p BindReadOnlyPaths=/root/.ba>    systemd-run -t         -p RootDirectory=/root/git/docker/.build/rootfs         -p Environment=SSL_CERT_DIR=/kaniko/certs -p Environment=PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin         -p BindReadOnlyPaths=/etc/resolv.conf         -p Bind>    systemd-run -t         -p RootDirectory=/root/git/docker/.build/rootfs         -p Environment=SSL_CERT_DIR=/kaniko/certs -p Environment=PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin         -p BindReadOnlyPaths=/etc/resolv.conf         -p Bind>

qemu:
	$(MAKE) initrd/installer.Dockerfile
	mkdir -p .build
	rm -rf .build/disk.img
	truncate -s 10G .build/disk.img
	$(MAKE) qqemu
qqemu:
	qemu-system-x86_64 -enable-kvm -m 2G \
	  -bios .build/rootfs/usr/share/ovmf/OVMF.fd \
	  -kernel .build/rootfs/src/custom.EFI \
	  -nographic -serial mon:stdio \
	  -device virtio-net-pci,netdev=n1 \
	  -netdev tap,id=n1,ifname=tap0,script=no,downscript=no \
	  -boot menu=on,splash-time=0 \
	  -drive file=.build/disk.img,format=raw,id=hd0,if=none \
	  -device virtio-blk-pci,drive=hd0

.PHONY: bootstrap-prepare
bootstrap-prepare:
	skopeo --override-os linux --override-arch amd64 copy --dest-tls-verify=false \
		docker://ghcr.io/kaniko-build/dist/chainguard-forks-kaniko/executor:$(KANIKO_VERSION) \
		docker://$(KANIKO_IMAGE)
	skopeo --override-os linux --override-arch amd64 copy --dest-tls-verify=false \
		docker://docker.io/library/debian:trixie \
		docker://$(REGISTRY)/distro/debian:trixie
	$(MAKE) -j1 get/source.Dockerfile
	$(SKOPEO_CMD) docker://$(REGISTRY)/get/source:latest

.PHONY: bootstrap-1-chain
bootstrap-1-chain: build_once = $(MAKE) -j1 bootstrap_once=1
bootstrap-1-chain:
	@set -e; \
	deps=$$(REGISTRY=$(call shell_quote,$(REGISTRY)) python3 mk/resolve.py bootstrap-1); \
	printf '%s\n' "$$deps" | while read -r package release; do \
		$(build_once) "$$package" version="$$release" </dev/null; \
	done
	$(build_once) bootstrap-1
