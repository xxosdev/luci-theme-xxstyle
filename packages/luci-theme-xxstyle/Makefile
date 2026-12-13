include $(TOPDIR)/rules.mk
PKG_NAME:=luci-theme-xxstyle
PKG_VERSION:=1.3.0
PKG_RELEASE:=1
PKG_LICENSE:=Apache-2.0
PKGARCH:=all
include $(INCLUDE_DIR)/package.mk

define Package/luci-theme-xxstyle
  SECTION:=luci
  CATEGORY:=LuCI
  TITLE:=XxStyle theme
  DEPENDS:=+luci-base
endef

define Build/Compile
endef

define Package/luci-theme-xxstyle/install
	$(CP) ./root/. $(1)/
	$(INSTALL_DIR) $(1)/www
	$(CP) ./htdocs/. $(1)/www/
	$(INSTALL_DIR) $(1)/usr/share/ucode/luci/template
	$(CP) ./ucode/template/. $(1)/usr/share/ucode/luci/template/
endef

define Package/luci-theme-xxstyle/postinst
#!/bin/sh
[ -n "$$IPKG_INSTROOT" ] && exit 0
/etc/uci-defaults/30-luci-theme-xxstyle
rm -f /tmp/luci-indexcache.*
/etc/init.d/rpcd reload >/dev/null 2>&1 || true
exit 0
endef

define Package/luci-theme-xxstyle/postrm
#!/bin/sh
[ -n "$$IPKG_INSTROOT" ] && exit 0
[ "$$1" = upgrade ] && exit 0
uci -q delete luci.themes.XxStyle
[ "$$(uci -q get luci.main.mediaurlbase)" != /luci-static/xxstyle ] || {
	if [ -d /www/luci-static/bootstrap ]; then
		uci set luci.main.mediaurlbase=/luci-static/bootstrap
	elif [ -d /www/luci-static/argon ]; then
		uci set luci.main.mediaurlbase=/luci-static/argon
	fi
}
uci commit luci
exit 0
endef

$(eval $(call BuildPackage,luci-theme-xxstyle))
