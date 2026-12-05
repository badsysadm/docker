ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=dpkg-cvecheck
ARG VERSION=0.1.0

FROM ${REGISTRY}/bin/dev/${NAME}:${VERSION} AS bin_image

FROM ${REGISTRY}/get/dep:latest AS build
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
ARG EMAIL="me@badsysadm.com"
ARG DEBFULLNAME="Egor Artemov"
ARG SOURCE_DATE_EPOCH=728438400

WORKDIR /src
RUN mkdir -p /target
COPY debian ./debian/
RUN sed -i "1s/@VERSION@/${VERSION}/" debian/changelog
RUN dh_prep
COPY --from=bin_image /target/ /src/debian/tmp/
COPY src/dpkg-cvecheck.py /src/debian/tmp/usr/bin/dpkg-cvecheck
COPY src/dpkg-vexgen.py /src/debian/tmp/usr/bin/dpkg-vexgen
COPY src/triage.py /src/debian/tmp/usr/lib/python3/dist-packages/triage.py
RUN dh_testdir
RUN dh_install
RUN dh_installdebconf
RUN dh_installdeb
RUN dh_installdirs
RUN dh_installlogcheck
RUN dh_installlogrotate
RUN dh_installmodules
RUN dh_installpam
RUN dh_installsystemd
RUN dh_installsystemduser 
RUN dh_installsysusers
RUN dh_installtmpfiles
RUN dh_installudev
RUN dh_link 
RUN dh_strip
RUN dh_fixperms
RUN dh_missing
RUN dh_strip_nondeterminism
RUN dh_makeshlibs
RUN dh_shlibdeps
RUN dh_perl
RUN dh_ucf
RUN dh_md5sums
RUN dh_gencontrol -- "-Vnell:Authors=${AUTHORS}"
RUN dh_builddeb --destdir=/target -- -Zxz -z9

FROM scratch
COPY --from=build /target/ /deb
COPY --from=build /src/debian/changelog /deb/changelog
