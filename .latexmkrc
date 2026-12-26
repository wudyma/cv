# Run beside each source so Lua, fonts, images and bibliographies resolve
# the same way from the repository root and from the document directories.
$pdf_mode = 4;
$do_cd = 1;
$lualatex = 'lualatex -interaction=nonstopmode -halt-on-error -file-line-error -synctex=1 %O %S';
$out_dir = 'aux';
@default_files = -f 'cv/main.tex'
    ? qw(cv/main.tex cv/main-zh.tex cv/short.tex cv/short-zh.tex research-statement/main.tex teaching-statement/main.tex)
    : ('main.tex');
