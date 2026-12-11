rm -rf package/emortal/luci-app-athena-led
git clone --depth=1 https://github.com/NONGFAH/luci-app-athena-led package/luci-app-athena-led
chmod +x package/luci-app-athena-led/root/etc/init.d/athena_led package/luci-app-athena-led/root/usr/sbin/athena-led
# 修改默认管理地址为 10.10.10.1（LAN 10.10.10.0/24）
sed -i 's/192.168.1.1/10.10.10.1/g' package/base-files/files/bin/config_generate
# 设备名称 LibWrt 改为 ZN-M2
sed -i "s/hostname='LibWrt'/hostname='ZN-M2'/g" package/base-files/files/bin/config_generate
# 默认中文语言
sed -i "s/option lang auto/option lang zh_cn/g" feeds/luci/modules/luci-base/root/etc/config/luci
# 默认 argon 主题
sed -i "s#option mediaurlbase /luci-static/bootstrap#option mediaurlbase /luci-static/argon#g" feeds/luci/modules/luci-base/root/etc/config/luci

# ---- sing-box 版本钉住 ----
# feeds/packages 的 net/sing-box 停在 1.12.25，但 luci-app-passwall 已按 sing-box >= 1.14.0 生成配置
# （hysteria2 的 idle_timeout/keep_alive_period/disable_path_mtu_discovery、rule_set 的 http_client 等
# 字段由 util_sing-box.lua 的 version_ge_1_14_0 分支控制，1.12 上这些能力直接缺失）。
# 上游 v1.14.9（2026-12-11）是当前 1.14 稳定版；1.15 还是 alpha，不要跟。PKG_HASH 是 codeload tar.gz 实测算的。
SB_VER="1.14.9"
SB_HASH="0ab5b568826632ee4e38354b269bf30d6737ac20639c48da03d4bc8c191beef3"
SB_MK="feeds/packages/net/sing-box/Makefile"
[ -f "$SB_MK" ] || { echo "FATAL: $SB_MK 不存在（feed 目录名或包路径变了？）" >&2; exit 1; }
sed -i "s|^PKG_VERSION:=.*|PKG_VERSION:=$SB_VER|" "$SB_MK"
sed -i "s|^PKG_HASH:=.*|PKG_HASH:=$SB_HASH|" "$SB_MK"
grep -qx "PKG_VERSION:=$SB_VER" "$SB_MK" && grep -qx "PKG_HASH:=$SB_HASH" "$SB_MK" \
    || { echo "FATAL: sing-box 钉版本失败（Makefile 格式变了？）" >&2; exit 1; }
echo "sing-box pinned: $(grep -m1 '^PKG_VERSION:=' "$SB_MK")"
