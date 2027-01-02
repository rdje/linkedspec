---
id: github-pages-book-publication
title: GitHub Pages publishes the LinkedSpec Book from main
answers:
  - "how is the LinkedSpec Book published to GitHub Pages"
  - "why did rdje.github.io/linkedspec return 404"
  - "where are rendered mdBook files deployed"
date: 2027-01-01
status: HOSTED-CI.4.1 enables the workflow source and owns the build. HOSTED-CI.4.2 verifies the first public deployment.
tags: [documentation, github-actions, mdbook, publication]
evidence: "The public URL returned 404 when the repository reported has_pages false and GitHub listed only the ci workflow. The Pages API now reports workflow and the requested URL. A local build of the published sources verified the home, Perl guide and 404 assets under /linkedspec/."
reverify: "gh api repos/rdje/linkedspec/pages --jq '{build_type,html_url}' && gh run list --repo rdje/linkedspec --workflow pages.yml --limit 3"
---

`.github/workflows/pages.yml` builds the mdBook with the GitHub Pages base path.
The build uploads `docs/linkedspec-book/book/`, an ignored directory. The
deployment job publishes that artifact to `https://rdje.github.io/linkedspec/`.
The workflow runs on pushes to `main` and allows manual runs from `main`.
