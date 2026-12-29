ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-coreutils-5.0
ARG VERSION=5.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-sed-4.0.9:4.0.9 AS sed-4-0-9-image
FROM scratch AS build
COPY --from=sed-4-0-9-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "patch -Np1", "--replace-with", "patch -s -Np1"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "make -f Makefile PREFIX=${PREFIX}\nmake -f Makefile PREFIX=${PREFIX} install", "--replace-with", "make -f Makefile PREFIX=${PREFIX} COREUTILS=\"basename cat chmod dirname echo env expr ln mkdir od rmdir sleep sort tail touch tr true uniq wc\" install"]
RUN ["/usr/bin/replace", "--file", "/pass.kaem", "--output", "/pass.kaem", "--match-on", "rm -r src/", "--replace-with", ""]
RUN ["/usr/bin/replace", "--file", "/steps/coreutils-5.0/mk/main.mk", "--output", "/steps/coreutils-5.0/mk/main.mk", "--match-on", "ALL=$(BINARIES) $(SRC_DIR)/cp $(SRC_DIR)/ls $(SRC_DIR)/install $(SRC_DIR)/md5sum $(SRC_DIR)/mv $(SRC_DIR)/rm $(SRC_DIR)/sha1sum", "--replace-with", "ALL=$(BINARIES) $(SRC_DIR)/cp $(SRC_DIR)/install $(SRC_DIR)/ls $(SRC_DIR)/mv $(SRC_DIR)/rm"]
# Mes libc provides a putenv stub. Use the replacement shipped with coreutils.
RUN ["/usr/bin/replace", "--file", "/steps/coreutils-5.0/mk/main.mk", "--output", "/steps/coreutils-5.0/mk/main.mk", "--match-on", "LIB_SRC = acl", "--replace-with", "src/env.o: CFLAGS += -Dputenv=rpl_putenv\nlib/putenv.o: CFLAGS += -DHAVE_STRING_H -DHAVE_STRCHR -DHAVE_MEMCPY\nLIB_SRC = putenv acl"]
