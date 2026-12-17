#!/bin/sh
set -eu

app_dir=${1:?usage: build.sh APP_DIR VERSION}
version=${2:?usage: build.sh APP_DIR VERSION}
out=$(pwd)/dist
mkdir -p "$out"
cd "$app_dir"
export CGO_ENABLED=0 GOWORK=off
for os in linux darwin windows; do
    ext=
    if [ "$os" = windows ]; then ext=.exe; fi
    for arch in amd64 arm64; do
        name="mygoolapk-mcp-$os-$arch$ext"
        echo "Building $name"
        GOOS=$os GOARCH=$arch go build -trimpath -buildvcs=false \
            -ldflags="-s -w -X main.version=$version" \
            -o "$out/$name" ./cmd/mygoolapk-mcp
    done
done

cd "$out"
shasum -a 256 mygoolapk-mcp-* > SHA256SUMS
