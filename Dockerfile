FROM ubuntu:26.04@sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd AS build

ARG RED_VERSION=0.6.6

WORKDIR /tmp

ADD --unpack=true https://www.rebol.com/downloads/v278/rebol-core-278-4-10.tar.gz ./
ADD --unpack=true https://github.com/red/red/archive/refs/tags/v${RED_VERSION}.tar.gz ./

RUN cd red-${RED_VERSION} && \
  echo 'Rebol[] do/args %red.r "-d -r --no-view %environment/console/CLI/console.red"' | ../rebol-core/rebol +q -s && \
  install console /usr/local/bin/red

FROM ubuntu:26.04@sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd AS runner

RUN dpkg --add-architecture i386 && \
  apt-get update && \
  apt-get install -y \
  libc6:i386 \
  libcurl4:i386 \
  libgdk-pixbuf-2.0-0:i386 && \
  rm -rf /var/lib/apt/lists/*

COPY --from=build /usr/local/bin/red /usr/local/bin/red

WORKDIR /opt/test-runner
COPY . .
ENTRYPOINT ["/opt/test-runner/bin/run.sh"]
