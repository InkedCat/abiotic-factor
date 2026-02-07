FROM debian:trixie-slim AS build

ARG DEBIAN_FRONTEND=noninteractive
COPY debian.sources /etc/apt/sources.list.d/
RUN apt-get update && apt-get install -y ca-certificates gnupg wget locales gosu tini winbind xvfb cabextract xdotool

# Setup WineHQ repository
RUN dpkg --add-architecture i386 && mkdir -pm755 /etc/apt/keyrings
RUN wget -O - https://dl.winehq.org/wine-builds/winehq.key | gpg --dearmor -o /etc/apt/keyrings/winehq-archive.key -
RUN wget -NP /etc/apt/sources.list.d/ https://dl.winehq.org/wine-builds/debian/dists/trixie/winehq-trixie.sources

RUN apt-get update -y && apt-get install -y --install-recommends winehq-stable

RUN wget -nv -O /usr/bin/winetricks https://raw.githubusercontent.com/Winetricks/winetricks/master/src/winetricks \
    && chmod +x /usr/bin/winetricks

# Install SteamCMD (bypassing interactive license agreement)
RUN echo steam steam/license note '' | debconf-set-selections \
    && echo steam steam/question select "I AGREE" | debconf-set-selections
RUN apt-get update -y && apt-get install -y steamcmd

RUN useradd -m steam
RUN mkdir /opt/abiotic-server && chown steam:steam /opt/abiotic-server

COPY ./scripts/ /opt/scripts
# Only scripts will be present in the folder
RUN chmod -R +x /opt/scripts

# Cleanup (to reduce final size)
RUN echo "en_US.UTF-8 UTF-8" > /etc/locale.gen && \
    locale-gen && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

FROM build

WORKDIR /home/steam

ENV WINEARCH=win64
ENV WINEPREFIX="/home/steam/.wine"
ENV WINEDEBUG=-all
# Prevent Wine from prompting about mono (which is not needed)
ENV WINEDLLOVERRIDES="mscoree="
ENV DISPLAY=:99

EXPOSE 7777/udp 27015/udp

ENTRYPOINT ["/usr/bin/tini", "--", "/opt/scripts/entrypoint.sh"]
CMD ["/opt/scripts/run-server.sh"]