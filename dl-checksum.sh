#!/usr/bin/env sh
set -e
APP=telegraf
MIRROR=https://dl.influxdata.com/${APP}/releases

# upstream publishes no checksum files on the mirror, so hash freshly
# downloaded artifacts (never a cached copy)
TMPDIR_DL=$(mktemp -d)
trap 'rm -rf "$TMPDIR_DL"' EXIT INT TERM

dl()
{
    ver=$1
    os=$2
    arch=$3
    archive_type=${4:-tar.gz}
    platform="${os}_${arch}"
    file="${APP}-${ver}_${platform}.${archive_type}"
    url="${MIRROR}/${file}"
    lfile="${TMPDIR_DL}/${file}"
    if ! curl -fsSL --proto '=https' --tlsv1.2 -o "$lfile" "$url"; then
        echo "failed to download ${url}" >&2
        exit 1
    fi
    sum=$(sha256sum "$lfile" | awk '{print $1}')
    rm -f "$lfile"
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "invalid sha256 for ${url}: '${sum}'" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver()
{
    ver=$1
    printf "  '%s':\n" "$ver"
    dl "$ver" darwin amd64
    dl "$ver" darwin arm64
    dl "$ver" freebsd amd64
    dl "$ver" freebsd armv7
    dl "$ver" freebsd i386
    dl "$ver" linux amd64
    dl "$ver" linux arm64
    dl "$ver" linux armel
    dl "$ver" linux armhf
    dl "$ver" linux i386
    dl "$ver" linux mips
    dl "$ver" linux mipsel
    dl "$ver" linux ppc64le
    dl "$ver" linux riscv64
    dl "$ver" linux s390x
    dl "$ver" windows amd64 zip
    dl "$ver" windows i386 zip
}

for v in "${@:-1.40.4}"; do
    dl_ver "$v"
done
