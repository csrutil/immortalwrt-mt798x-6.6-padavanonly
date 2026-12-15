# mt_wifi 7.6.7.3

The package uses `dl/mt79xx_20250408-705eb4.tar.xz` from
[hanwckf](https://github.com/hanwckf/immortalwrt-mt798x/tree/07a9d298f2bba66b1e274bf4b8b1949d920ad8d1/dl).
It applies `patches/` without copying the older `src/` tree.

## 7.6.7.3 patch sources

* 002–064: [chasey-dev's 7.6.7.3 patches](https://github.com/chasey-dev/immortalwrt-mt798x-rebase/tree/419ca3e139f3052a243fed30ae2795552910ac59/package/mtk/drivers/mt_wifi/patches-7673),
  including the SAEnguine fixes. Omit 001 because this kernel exports
  `mt_mtd_*_nm_wifi`, not `mt_eeprom_*_wifi`. Omit 034 and 035 for Linux 6.6.
* 065–069: local device-tree MAC lookup, site survey, iwinfo, scan timing,
  ACK timeout and roaming integration. The iwinfo center-channel query and
  MAP channel list share 0x09C0; the one-byte query selects iwinfo.
* 070–072: retain local controlled-port, station and action-frame checks.

Build with `make -j8 package/mtk/drivers/mt_wifi/compile V=s`. A successful
build does not verify radio operation. On a test device, check the band MACs,
WPA2 and WPA3 association, DHCP, traffic and `iwinfo` on both bands.
