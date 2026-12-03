FROM swift:6.2-noble AS build
WORKDIR /build
COPY Package.* ./
RUN swift package resolve
COPY . .
RUN swift build -c release --product Run --static-swift-stdlib
RUN mkdir /staging && cp "$(swift build -c release --show-bin-path)/Run" /staging/

FROM ubuntu:noble
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates tzdata libcurl4 librsvg2-bin fonts-inter fonts-dejavu-core fonts-noto-cjk fontconfig && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=build /staging /app
ENV PORT=8080
EXPOSE 8080
CMD ["sh", "-c", "./Run serve --env production --hostname 0.0.0.0 --port ${PORT}"]
