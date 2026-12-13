.PHONY: site
site:
	@Rscript -e 'settings <- if (curl::has_internet()) list() else list(home = list(sidebar = FALSE)); pkgdown::build_site(preview = FALSE, override = settings)'
