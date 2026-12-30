.PHONY: kaniko clean bootstrap

LIST_ARTIFACTS := find .build/rootfs/ \( -path .build/rootfs/kaniko -o -path .build/rootfs/etc/hosts -o -path .build/rootfs/etc/resolv.conf \) -prune -o -type f -print0

version ?=
name ?=
ifneq ($(version),)
    BUILD_ARG_VERSION = --build-arg VERSION=$(version)
endif
ifneq ($(name),)
    BUILD_ARG_NAME = --build-arg NAME=$(name)
endif

shell_quote = '$(subst ','"'"',$(1))'
BUILD_ARG_NELL = --build-arg $(call shell_quote,REGISTRY=$(REGISTRY)) \
                 --build-arg $(call shell_quote,AUTHORS=$(AUTHORS))

ifneq ($(BOOTSTRAP_JOBS),)
nell/bootstrap/16-bs-gcc-%/03_bin.Dockerfile nell/bootstrap/17-bs-gcc-%/03_bin.Dockerfile: private BUILD_ARG_NELL += --build-arg $(call shell_quote,BOOTSTRAP_JOBS=$(BOOTSTRAP_JOBS))
endif

kaniko:
	mkdir -p .build/oci-bundle .build/rootfs
	skopeo copy --src-tls-verify=false docker://$(KANIKO_IMAGE) oci:.build/oci-bundle:latest
	umoci raw unpack --image .build/oci-bundle .build/rootfs

%Dockerfile: clean kaniko
	mkdir -p "$(shell dirname $(realpath $@))"
	mkdir -p /tmp/cache
	@echo "$(shell dirname $(realpath $@))"
	systemd-run -t \
		-p RootDirectory=$(realpath .build/rootfs/) \
		-p Environment=SSL_CERT_DIR=/kaniko/certs \
		-p BindReadOnlyPaths=/etc/hosts \
		-p BindReadOnlyPaths=/etc/resolv.conf \
		-p BindReadOnlyPaths=/etc/ssl/certs:/kaniko/certs \
		-p BindReadOnlyPaths=$(realpath $@):/kaniko/Dockerfile.source \
		-p BindReadOnlyPaths=$(shell dirname $(realpath $@)):/kaniko/context \
		 /kaniko/executor --context /kaniko/context  --ignore-path /proc --ignore-path=/sys --ignore-path=/dev -f /kaniko/Dockerfile.source $(BUILD_ARG_VERSION) $(BUILD_ARG_NAME) $(if $(filter nell/%,$@),$(BUILD_ARG_NELL)) --no-push --force --oci-layout-path /kaniko/oci
#	@rm -rf .build/rootfs/kaniko
#--snapshot-mode=time # --single-snapshot --use-new-run
 # --snapshot-mode=redo

%:
	@if [ -z "$(version)" ]; then \
		echo "Error: version is not set (use make $@ version=X.XX)"; \
		exit 1; \
	fi
	if ! curl -I --silent -f -k -H "Accept: application/vnd.docker.distribution.manifest.v2+json" $(REGISTRY)/v2/src/$(section)/$@/manifests/$(version) >/dev/null; then \
		$(MAKE) nell/$(section)/$@/01_src.Dockerfile version=$(version) name=$@; \
		$(SKOPEO_CMD) docker://$(REGISTRY)/src/$(section)/$@:$(version); \
	fi
	if ! curl -I --silent -f -k -H "Accept: application/vnd.docker.distribution.manifest.v2+json" $(REGISTRY)/v2/dep/$(section)/$@/manifests/$(version) >/dev/null; then \
		$(MAKE) nell/$(section)/$@/02_dep.Dockerfile version=$(version) name=$@; \
		$(SKOPEO_CMD) docker://$(REGISTRY)/dep/$(section)/$@:$(version); \
	fi
	$(MAKE) nell/$(section)/$@/03_bin.Dockerfile version=$(version) name=$@
	$(LIST_ARTIFACTS) | xargs -0 sha256sum | sort > .sha256_1

	$(MAKE) nell/$(section)/$@/03_bin.Dockerfile version=$(version) name=$@
	$(LIST_ARTIFACTS) | xargs -0 sha256sum | sort > .sha256_2
	diff .sha256_1 .sha256_2
	$(SKOPEO_CMD) docker://$(REGISTRY)/bin/$(section)/$@:$(version)
	@if [ -f "nell/$(section)/$@/04_deb.Dockerfile" ]; then \
		$(MAKE) nell/$(section)/$@/04_deb.Dockerfile version=$(version) name=$@ && \
		$(SKOPEO_CMD) docker://$(REGISTRY)/deb/$(section)/$@:$(version); \
	fi

run:
	systemd-run -t \
		-p RootDirectory=$(realpath .build/rootfs/) \
		-p Environment=SSL_CERT_DIR=/kaniko/certs \
		-p BindReadOnlyPaths=/etc/resolv.conf \
		-p BindReadOnlyPaths=/etc/ssl/certs:/kaniko/certs \
		-p BindReadOnlyPaths=/root/.bashrc:/root/.bashrc \
		/bin/sh

all:
	echo Hello

clean:
	rm -rf .build
