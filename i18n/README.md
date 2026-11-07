# Translations kept in separate files

English and French are written inline in `pages/*.xml` (`lang="en"` / `lang="fr"`).
Other languages are kept here, one folder per language, so that a page can be
translated without editing the page itself.

```
i18n/
  ja/
    principles.xml   translation of pages/principles.xml
    _template.xml    translation of the menu and footer in site_templates/html_template.html
```

Each file is a list of units pairing an English source element with its translation:

```xml
<unit>
  <src>1.2 Data is subject to version control (Subversion, Git).</src>
  <tgt>1.2 データはバージョン管理（Subversion、Git）の対象とする。</tgt>
</unit>
```

At build time, `xsl/build_html.xsl` finds each `lang="en"` element whose text
(with whitespace collapsed) matches a `<src>`, and adds a copy of it with
`lang="ja"` holding the `<tgt>` content. Markup such as links can be used in
`<tgt>`. The generated HTML has the same shape as for French, so the site stays
static and needs no extra tools.

The build reports two kinds of problems:

- `not yet translated`: an English element has no matching unit. English is
  shown in its place.
- `no longer matches`: a unit's `<src>` matches no English text, usually because
  the English was revised. Update `<src>` and `<tgt>`.

## Adding a language

1. Create `i18n/<code>/` with translation files.
2. Add the code to the `i18nLangs` parameter in `xsl/build_html.xsl`.
3. Add the code to the two language-switching rules in `css/endings.scss`.
