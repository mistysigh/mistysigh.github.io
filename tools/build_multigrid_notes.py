#!/usr/bin/env python3
"""Render the multigrid notes and their chapter navigation."""

from build_dg_guide import ROOT, markdown, page

SERIES_PATH = '/notes/multigrid/'
SOURCE = ROOT / 'content/notes/multigrid'
OUTPUT = ROOT / 'notes/multigrid'
PAGES = (
    ('', '多重网格法：从误差传播到 MATLAB 实现', '几何多重网格、预条件与扩展算法'),
    ('two-grid', '平滑与粗网格校正', '一维 Poisson、能量投影与两网格收敛证明'),
    ('cycles', '多层循环与二维实现', 'Galerkin V/W 循环、FMG 与 MG-PCG'),
    ('extensions', '四阶、AMG 与非线性 FAS', '边界条件、代数平滑性与非线性粗方程'),
)


def main() -> None:
    for slug, title, subtitle in PAGES:
        destination = OUTPUT / slug / 'index.html'
        destination.parent.mkdir(parents=True, exist_ok=True)
        route = SERIES_PATH + (slug + '/' if slug else '')
        fragment = markdown(SOURCE / f'{slug or "index"}.md')
        assets = ''
        if slug == 'two-grid':
            assets = ('<link rel="stylesheet" href="/css/multigrid-note.css">'
                      '<script defer src="/notes/multigrid/modes.js"></script>')
        destination.write_text(
            page(title, subtitle, 'https://mistysigh.github.io' + route, fragment,
                 series_title='多重网格笔记', series_path=SERIES_PATH,
                 note_class='multigrid-note', extra_assets=assets),
            encoding='utf-8',
        )
        print(f'Built {destination.relative_to(ROOT)}')


if __name__ == '__main__':
    main()
