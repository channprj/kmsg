# kmsg convenience targets.
# Building still uses `swift build` directly (see CLAUDE.md); these issue
# versions ({head}.{yearweek}.{patch}). See VERSIONING.md.

.PHONY: version release release-major release-push

version: ## Print the current version
	@sh scripts/headver2.sh current

release: ## Release: bump VERSION, commit, tag v<version>
	@sh scripts/release.sh

release-major: ## Head release: head+1, then release
	@sh scripts/release.sh major

release-push: ## Release, then push commit + tag (triggers release workflow)
	@sh scripts/release.sh
	@git push --follow-tags
