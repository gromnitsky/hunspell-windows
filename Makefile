date := $(shell date -I)
ARCH := $(shell uname -m)
out := _out/$(ARCH)
os := $(out)/container
rpm := $(out)/rpm
_dir := $(dir $(realpath $(lastword $(MAKEFILE_LIST))))

$(out)/hunspell-windows-$(date).zip: $(out)/.rpm.unpack
	rm -f $@
	mv $(os)/usr/$(ARCH)-w64-mingw32/sys-root/mingw/bin $(os)/usr/
	rm -rf $(os)/usr/$(ARCH)-w64-mingw32
	find $(os) -type l -print0 | xargs -0r rm
	ls $(rpm) > $(os)/src.txt
	cd $(os) && zip -qr $(CURDIR)/$@ .

$(out)/.rpm.unpack: $(out)/.rpm.download
	mkdir -p $(os)
	$(MAKE) -f $(_dir)/Makefile -s --no-print-directory $(or $(patsubst %.rpm, %.unpacked, $(wildcard $(rpm)/*.rpm)), $(error No RPMs))
	touch $@

$(out)/.rpm.download: rpm.txt
	mkdir -p $(os)
	grep -vE '^\s*[#]' $< | xargs -r dnf --config=$(_dir)/dnf/dnf.conf --setopt=reposdir=$(_dir)/dnf --setopt=cachedir=$(out)/dnf-cache download --destdir=$(rpm) --arch $(ARCH) --arch noarch
	touch $@

%.unpacked: %.rpm
	bsdtar xfU $< -C $(os) \
	 --exclude usr/$(ARCH)-w64-mingw32/sys-root/mingw/include \
	 --exclude usr/$(ARCH)-w64-mingw32/sys-root/mingw/lib \
	 --exclude usr/$(ARCH)-w64-mingw32/sys-root/mingw/libexec \
	 --exclude usr/$(ARCH)-w64-mingw32/sys-root/mingw/share \

# we only need 1 library from this package
$(rpm)/mingw64-gettext-%.unpacked: $(rpm)/mingw64-gettext-%.rpm
	bsdtar xfU $< -C $(os) usr/$(ARCH)-w64-mingw32/sys-root/mingw/bin/libintl-8.dll
