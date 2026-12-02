# Digital Brain Project - Standard Operation Procedures
This repository contains the Standard operation procedures (SOP) for data acquisition, behavioral tasks, and data management for the Digital Brain Project (DBP). 

The final documentation will be hosted at [digital-brain-project.github.io/dbp.sops](https://digital-brain-project.github.io/dbp.sops/).

## Editing and building the documentation pages
The site is built with [MkDocs](https://www.mkdocs.org/). Each page is a Markdown file in the `docs/` folder, and the sidebar navigation is defined in the `nav:` section of `mkdocs.yml`. To edit an existing page, simply change the corresponding `.md` file. To add a new page, create a new `.md` file in `docs/` and add an entry for it under `nav:` in `mkdocs.yml`. Images, PDFs and other files go into `docs/assets/` and can be linked from a page with a relative path, e.g. `[sequence](assets/pdfs/file.pdf)`.

To preview your changes, install the required packages once (ideally in a fresh Python environment) and then start the local preview server from the repository root:

```bash
pip install -r requirements.txt
mkdocs serve
```

Then open http://127.0.0.1:8000 in your browser. The preview updates automatically every time you save a file. To build the static website instead, run `mkdocs build`. This writes the HTML files to the `site/` folder, and you can open `site/index.html` directly in your browser.

Please submit your edits as pull requests for the repository. 