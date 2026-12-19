"""The yacc and lex steps the sbin/ipf programs share (sbin/ipf/*/Makefile).

Each program makes <p>_y.c and <p>_y.h from its parser source with `yacc -d` and renames the yy symbols to <p>_yy, and makes <p>_l.c and
<p>_l.h from the common lexer.c and lexer.h the same way, as the Makefiles' sed rules do."""

def ipf_parser(p, y_src, fix_names = False):
    """Genrules <p>_y_c, <p>_y_h, <p>_l_c, <p>_l_h with outputs <p>_y.c, <p>_y.h, <p>_l.c, <p>_l.h.

    fix_names: the ipnat and ipmon Makefiles also rewrite y.tab.c and y.tab.h in the text (`#line`, comments) to the new names."""
    yc = " -e 's/y.tab.c/%s_y.c/'" % p if fix_names else ""
    yh = " -e 's/y.tab.h/%s_y.h/'" % p if fix_names else ""
    for ext, tab, extra in [("c", "y.tab.c", yc), ("h", "y.tab.h", yh)]:
        native.genrule(
            name = "%s_y_%s" % (p, ext),
            srcs = [y_src],
            outs = ["%s_y.%s" % (p, ext)],
            cmd = "W=$$PWD && T=$$(mktemp -d) && (cd $$T && /usr/bin/yacc -d $$W/$(location %s)) && sed -e 's/yy/%s_yy/g' -e \"s|$$W/||g\"%s $$T/%s > $@" % (y_src, p, extra, tab),
        )
    native.genrule(
        name = "%s_l_c" % p,
        srcs = ["//sbin/ipf/common:lexer.c"],
        outs = ["%s_l.c" % p],
        cmd = "sed -e 's/yy/%s_yy/g' -e 's/y.tab.h/%s_y.h/' -e 's/lexer.h/%s_l.h/' $< > $@" % (p, p, p),
    )
    native.genrule(
        name = "%s_l_h" % p,
        srcs = ["//sbin/ipf/common:lexer.h"],
        outs = ["%s_l.h" % p],
        cmd = "sed -e 's/yy/%s_yy/g' $< > $@" % p,
    )
