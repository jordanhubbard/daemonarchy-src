"""Locale source filtering shared by share/monetdef, msgdef, numericdef, timedef and their _unicode directories."""

def locale_grep(category, locales):
    """For each locale: `grep -v -E '^(#$|#[ ])' < L.src > L.out`, as the .src.out suffix rule of the directory's Makefile does.

    The Makefile installs L.out as /usr/share/locale/L/<category>; the :all filegroup collects the outputs.
    """
    for l in locales:
        native.genrule(
            visibility = ["//visibility:public"],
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

def _cs(l):
    # The charset of a locale name: the text after its last dot, without an @modifier.
    return l.rsplit(".", 1)[1].split("@")[0]

def localedef_collate(cldr, locales, mapped):
    """LC_COLLATE files of share/colldef and share/colldef_unicode: `localedef -l -D -U -i src -V cldr -f map.<charset> out`."""
    entries = [(l, l) for l in locales] + [(t, f) for (f, t) in mapped]
    for (t, f) in entries:
        native.genrule(
            visibility = ["//visibility:public"],
            name = "collate_" + t,
            srcs = [f + ".src", "//tools/tools/locale/etc:final-maps/map." + _cs(t)],
            outs = [t + ".LC_COLLATE"],
            cmd = "$(location //usr.bin/localedef:localedef) -l -D -U -i $(location %s.src) -V %s -f $(location //tools/tools/locale/etc:final-maps/map.%s) $(@D)/%s" % (f, cldr, _cs(t), t),
            tools = ["//usr.bin/localedef:localedef"],
        )
    native.filegroup(
        name = "all",
        srcs = [":collate_" + t for (t, f) in entries],
        visibility = ["//visibility:public"],
    )

def localedef_ctype(locales, pairs):
    """LC_CTYPE files of share/ctypedef: `localedef -l -D -U -c -w widths.txt -f map.<charset> -i src out`."""
    for l in locales:
        s = pairs.get(l, l)
        native.genrule(
            visibility = ["//visibility:public"],
            name = "ctype_" + l,
            srcs = [s + ".src", "//tools/tools/locale/etc:final-maps/map." + _cs(l), "//tools/tools/locale/etc:final-maps/widths.txt"],
            outs = [l + ".LC_CTYPE"],
            cmd = "$(location //usr.bin/localedef:localedef) -l -D -U -c -w $(location //tools/tools/locale/etc:final-maps/widths.txt) -f $(location //tools/tools/locale/etc:final-maps/map.%s) -i $(location %s.src) $(@D)/%s" % (_cs(l), s, l),
            tools = ["//usr.bin/localedef:localedef"],
        )
    native.filegroup(
        name = "all",
        srcs = [":ctype_" + l for l in locales],
        visibility = ["//visibility:public"],
    )
