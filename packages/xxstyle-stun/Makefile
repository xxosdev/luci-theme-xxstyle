include $(TOPDIR)/rules.mk

PKG_NAME:=xxstyle-stun
PKG_VERSION:=1.3.0
PKG_RELEASE:=1
PKG_LICENSE:=Apache-2.0

include $(INCLUDE_DIR)/package.mk

define Package/xxstyle-stun
  SECTION:=net
  CATEGORY:=Network
  TITLE:=XxStyle lightweight RFC 5780 STUN NAT probe
  URL:=https://github.com/xxosdev/luci-theme-xxstyle
endef

define Package/xxstyle-stun/description
  Lightweight standalone C RFC 5780 dual-socket STUN NAT classifier
  used by XxStyle OpenWrt dashboard (luci-app-xxstyle / xxstyle-data).
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)
	$(CP) ./src/* $(PKG_BUILD_DIR)/
endef

define Build/Compile
	$(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_CPPFLAGS) $(TARGET_LDFLAGS) \
		-Os -Wall -Wextra \
		-o $(PKG_BUILD_DIR)/xxstyle-stun $(PKG_BUILD_DIR)/xxstyle-stun.c
endef

define Package/xxstyle-stun/install
	$(INSTALL_DIR) $(1)/usr/libexec
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/xxstyle-stun $(1)/usr/libexec/xxstyle-stun
endef

$(eval $(call BuildPackage,xxstyle-stun))
