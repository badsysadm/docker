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
bootstrap-1-chain: build_stage = $(MAKE) -j1
bootstrap-1-chain:
	@set -e; \
	ensure_stage() { \
		status=$$(curl -sSkI -o /dev/null -w '%{http_code}' \
			-H 'Accept: application/vnd.oci.image.manifest.v1+json, application/vnd.docker.distribution.manifest.v2+json' \
			"$(REGISTRY)/v2/$$1/$$section/$$package/manifests/$$release"); \
		case "$$status" in \
			200) echo "Skip $$1/$$section/$$package:$$release"; return 0 ;; \
			404) ;; \
			*) echo "Registry HTTP $$status: $$1/$$section/$$package:$$release" >&2; exit 1 ;; \
		esac; \
		case "$$1" in \
			bin) ensure_stage dep 02_dep ;; \
			dep) ensure_stage src 01_src ;; \
		esac; \
		$(build_stage) "nell/$$section/$$package/$$2.Dockerfile" version="$$release" name="$$package" </dev/null; \
		$(SKOPEO_CMD) "docker://$(REGISTRY)/$$1/$$section/$$package:$$release"; \
	}; \
	deps=$$(REGISTRY=$(call shell_quote,$(REGISTRY)) python3 mk/resolve.py bootstrap-1); \
	section=bootstrap; \
	printf '%s\n' "$$deps" | while read -r package release; do \
		ensure_stage bin 03_bin; \
	done; \
	section=distro; package=bootstrap-1; \
	release="$(version)"; \
	if [ -z "$$release" ]; then release=$$(sed -n 's/^ARG VERSION=//p' nell/distro/bootstrap-1/03_bin.Dockerfile); fi; \
	ensure_stage bin 03_bin; \
	skopeo copy --src-tls-verify=false --dest-tls-verify=false \
		docker://$(REGISTRY)/bin/distro/bootstrap-1:$$release \
		docker://$(REGISTRY)/distro/build:latest

.PHONY: bootstrap-2-chain
bootstrap-2-chain: private SHELL := /bin/bash
bootstrap-2-chain: private .SHELLFLAGS := -o pipefail -c
bootstrap-2-chain:
	$(MAKE) -s --no-print-directory resolve-deps package=bootstrap-2 | \
	while read -r package release; do \
		$(MAKE) -j1 "$$package" version="$$release" bootstrap_once=1 </dev/null || exit 1; \
	done
	$(MAKE) -j1 bootstrap-2 bootstrap_once=1
