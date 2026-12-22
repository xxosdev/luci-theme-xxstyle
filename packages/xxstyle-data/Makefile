include $(TOPDIR)/rules.mk
PKG_NAME:=xxstyle-data
PKG_VERSION:=1.3.4
PKG_RELEASE:=1
PKG_LICENSE:=Apache-2.0
PKGARCH:=all
include $(INCLUDE_DIR)/package.mk

define Package/xxstyle-data
  SECTION:=luci
  CATEGORY:=LuCI
  TITLE:=XxStyle OpenWrt telemetry collector & backend
  DEPENDS:=+ucode +ucode-mod-fs +ucode-mod-ubus +ucode-mod-uci +rpcd
endef

define Build/Compile
endef

define Package/xxstyle-data/install
	$(CP) ./root/. $(1)/
	chmod 0755 \
		$(1)/etc/init.d/xxstyle-collector \
		$(1)/usr/libexec/xxstyle-run \
		$(1)/usr/libexec/xxstyle-upgrade.sh \
		$(1)/usr/libexec/rpcd/xxstyle
endef

define Package/xxstyle-data/conffiles
/etc/config/xxstyle
endef

define Package/xxstyle-data/postinst
#!/bin/sh
[ -n "$$IPKG_INSTROOT" ] && exit 0
rm -f /tmp/luci-indexcache.*
/etc/init.d/rpcd reload >/dev/null 2>&1 || true
/etc/init.d/xxstyle-collector enable >/dev/null 2>&1 || true
/etc/init.d/xxstyle-collector restart >/dev/null 2>&1 || true
exit 0
endef

define Package/xxstyle-data/prerm
#!/bin/sh
[ -n "$$IPKG_INSTROOT" ] && exit 0
/etc/init.d/xxstyle-collector stop >/dev/null 2>&1 || true
/etc/init.d/xxstyle-collector disable >/dev/null 2>&1 || true
rm -f /tmp/xxstyle-history.json /tmp/xxstyle-history.json.new
exit 0
endef

$(eval $(call BuildPackage,xxstyle-data))
