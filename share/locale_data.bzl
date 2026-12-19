"""Locale source filtering shared by share/monetdef, msgdef, numericdef, timedef and their _unicode directories."""

def locale_grep(category, locales):
    """For each locale: `grep -v -E '^(#$|#[ ])' < L.src > L.out`, as the .src.out suffix rule of the directory's Makefile does.

    The Makefile installs L.out as /usr/share/locale/L/<category>; the :all filegroup collects the outputs.
    """
    for l in locales:
        native.genrule(
            name = "out_" + l,
            srcs = [l + ".src"],
            outs = [l + ".out"],
            cmd = "grep -v -E '^(#$$|#[ ])' < $< > $@",
        )
    native.filegroup(
        name = "all",
        srcs = [":out_" + l for l in locales],
        visibility = ["//visibility:public"],
    )
