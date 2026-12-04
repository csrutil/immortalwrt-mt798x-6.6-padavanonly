# List the available commands.
default:
    @just --list

mt7981 := "xiaomi_mi-router-wr30u-stock cudy_tr3000-v1"
mt7986 := "xiaomi_redmi-router-ax6000-stock netcore_n60-pro"
all_targets := mt7981 + " " + mt7986
targets := all_targets
selected := if targets == "" { all_targets } else { targets }

# Update and install package feeds, then remove entries with Kconfig loops.
install:
    ./scripts/feeds update -a
    ./scripts/feeds install -a
    ./scripts/feeds uninstall openappid snort3 knot-resolver dnsdist

# Replace .config with a single-device config. Run `just install` first.
configure device:
    #!/usr/bin/env bash
    set -euo pipefail
    device={{quote(device)}}
    for soc in mt7981 mt7986; do
        if [[ $soc == mt7981 ]]; then
            profiles=({{mt7981}})
            defconfig=defconfig/mt7981-ax3000.config
        else
            profiles=({{mt7986}})
            defconfig=defconfig/mt7986-ax6000.config
        fi
        for profile in "${profiles[@]}"; do
            if [[ $device == "$profile" ]]; then
                sed -e '/^CONFIG_TARGET_mediatek_mt798[16]=/c\CONFIG_TARGET_mediatek_filogic=y' \
                    -e '/^CONFIG_TARGET_MULTI_PROFILE=/d' \
                    -e '/^CONFIG_TARGET_PER_DEVICE_ROOTFS=/d' \
                    -e '/^CONFIG_TARGET_DEVICE_/d' "$defconfig" > .config
                printf 'CONFIG_TARGET_mediatek_filogic_DEVICE_%s=y\n' "$device" >> .config
                make defconfig RECURSIVE_DEP_IS_ERROR=1
                grep -Fxq "CONFIG_TARGET_PROFILE=\"DEVICE_$device\"" .config
                exit
            fi
        done
    done
    printf 'Unknown device: %s\nSupported devices: %s\n' "$device" '{{mt7981}} {{mt7986}}' >&2
    exit 1

# Compile one device; output goes to bin/targets/mediatek/filogic/.
compile device: (configure device)
    FORCE_UNSAFE_CONFIGURE=1 make -j"$(nproc)"

# Compile a space-separated list of targets. An empty list means all supported targets.
build:
    #!/usr/bin/env bash
    set -euo pipefail
    read -r -a devices <<< {{quote(selected)}}
    for device in "${devices[@]}"; do just compile "$device"; done

# Compile all supported devices in sequence because they share .config.
compile-all:
    just targets='' build
