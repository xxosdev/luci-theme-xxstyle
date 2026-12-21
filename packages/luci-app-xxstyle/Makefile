include $(TOPDIR)/rules.mk
PKG_NAME:=luci-app-xxstyle
PKG_VERSION:=1.3.2
PKG_RELEASE:=1
PKG_LICENSE:=Apache-2.0
PKGARCH:=all
include $(INCLUDE_DIR)/package.mk

define Package/luci-app-xxstyle
  SECTION:=luci
  CATEGORY:=LuCI
  TITLE:=XxStyle app
  DEPENDS:=+luci-base +xxstyle-data
endef

define Build/Compile
endef

define Package/luci-app-xxstyle/install
	$(CP) ./root/. $(1)/
	$(INSTALL_DIR) $(1)/www
	$(CP) ./htdocs/. $(1)/www/
endef

define Package/luci-app-xxstyle/postinst
#!/bin/sh
[ -n "$$IPKG_INSTROOT" ] && exit 0
rm -f /tmp/luci-indexcache.*
/etc/init.d/rpcd reload >/dev/null 2>&1 || true
exit 0
endef

$(eval $(call BuildPackage,luci-app-xxstyle))
