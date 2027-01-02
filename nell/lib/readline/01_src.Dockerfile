ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=readline

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=8.3.6

RUN release="${VERSION%.*}" && \
    install -d /src/readline /src/patches && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/readline/readline-${release}.tar.gz" 2>/tmp/readline-wget.err | \
    tar -xzf - -C /src/readline --strip-components=1 || { cat /tmp/readline-wget.err >&2; exit 1; }

RUN release="${VERSION%.*}" && \
    for n in $(seq 1 "${VERSION##*.}"); do \
        file=$(printf 'readline%s%s-%03d' "${release%.*}" "${release#*.}" "$n") && \
        wget --tries=3 -nv -O "/src/patches/$file" \
            "https://ftp.gnu.org/gnu/readline/readline-${release}-patches/$file" || exit 1; \
    done

FROM scratch
COPY --from=build /src/ /src/
