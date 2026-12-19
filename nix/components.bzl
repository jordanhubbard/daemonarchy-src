"""nix_component: the Nix package of one src directory, from the install layout read out of its Makefile (NIX-004)."""

load(":install.bzl", "nix_install")

def component_name(dir):
    """Target name in //nix of the package of a src directory: bin/ls -> bin_ls."""
    return dir.replace("/", "_")

def nix_component(dir, files = {}, renames = {}, man = [], mlinks = [], links = [], symlinks = [], tests = [], tests_tree = None, tests_dir = ""):
    """One nix_install for the directory `dir`; files maps a Bazel label to 'DESTDIR-relative dir[:mode]'."""
    nix_install(
        name = component_name(dir),
        pname = dir.replace("/", "-"),
        system = select({
            "@platforms//cpu:aarch64": "aarch64-freebsd",
            "//conditions:default": "x86_64-freebsd",
        }),
        files = files,
        renames = renames,
        man = man,
        mlinks = mlinks,
        links = links,
        symlinks = symlinks,
        tests = tests[0] if tests else None,
        tests_data = tests[1] if tests else None,
        tests_dir = tests[2] if tests else tests_dir,
        tests_tree = tests_tree,
    )

def nix_components(components):
    """Instantiate every component dict (keys of nix_component) and return the list of target names."""
    names = []
    for c in components:
        nix_component(**c)
        names.append(component_name(c["dir"]))
    return names
