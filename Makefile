ARCHS = amd64 arm64 armhf

.PHONY: $(shell ls)

help:
	@echo "usage: make [action]"
	@echo ""
	@echo "available actions:"
	@echo ""
	@echo "  dl"
	@echo "  build"
	@echo ""

dl:
	rm -rf debs && mkdir debs
	@set -e; \
	jq -r '.[] | "\(.url) \(.sha256)"' deb.json | while read -r URL HASH; do \
		FILE="$$(basename "$$URL")"; \
		echo "Downloading $$FILE..."; \
		curl -fsSL "$$URL" -o "debs/$$FILE"; \
		echo "$$HASH  debs/$$FILE" | sha256sum -c -; \
	done

build:
	@[ -n "$$APT_PRIV_KEY" ] || { echo "APT_PRIV_KEY is missing"; exit 1; }

	PUB_FP=$$(gpg --show-keys --with-colons mediamtx.asc | awk -F: '/^fpr:/ {print $$10; exit}'); \
	PRIV_FP=$$(echo "$$APT_PRIV_KEY" | gpg --show-keys --with-colons | awk -F: '/^fpr:/ {print $$10; exit}'); \
	[ $$PUB_FP = $$PRIV_FP ] || { echo "mediamtx.asc and APT_PRIV_KEY do not correspond"; exit 1; }

	rm -rf dist && mkdir -p dist/dists/stable/main

	set -e; \
	for ARCH in $(ARCHS); do \
		mkdir -p "dist/dists/stable/main/binary-$$ARCH"; \
		( \
			cd debs; \
			for DEB in *_$$ARCH.deb; do \
				[ -e "$$DEB" ] && apt-ftparchive packages "$$DEB"; \
			done \
		) > "dist/dists/stable/main/binary-$$ARCH/Packages"; \
		gzip -k -f "dist/dists/stable/main/binary-$$ARCH/Packages"; \
	done

	cd dist/dists/stable && apt-ftparchive \
	-o APT::FTPArchive::Release::Origin="MediaMTX" \
	-o APT::FTPArchive::Release::Label="MediaMTX" \
	-o APT::FTPArchive::Release::Suite="stable" \
	-o APT::FTPArchive::Release::Codename="stable" \
	-o APT::FTPArchive::Release::Architectures="$(ARCHS)" \
	-o APT::FTPArchive::Release::Components="main" \
	release . > Release.tmp && mv Release.tmp Release

	rm -rf gpg-tmp && mkdir gpg-tmp
	echo "$$APT_PRIV_KEY" | gpg --homedir ./gpg-tmp --batch --import
	gpg --homedir ./gpg-tmp --batch --yes --clearsign -o dist/dists/stable/InRelease dist/dists/stable/Release
	gpg --homedir ./gpg-tmp --batch --yes -abs -o dist/dists/stable/Release.gpg dist/dists/stable/Release
	rm -rf ./gpg-tmp

	cp debs/* dist/

	cp mediamtx.asc dist/
