.PHONY: check

check:
	sh -n scripts/build.sh scripts/collect-package.sh scripts/prepare-ports.sh \
		scripts/poudriere-build.sh scripts/publish-matrix.sh scripts/publish.sh \
		scripts/sign.sh scripts/sync-version.sh \
		scripts/test.sh scripts/validate-port.sh
	./scripts/validate-port.sh
	@if command -v shellcheck >/dev/null 2>&1; then \
		shellcheck scripts/*.sh; \
	fi
	@if command -v actionlint >/dev/null 2>&1; then \
		actionlint .github/workflows/*.yml; \
	fi
