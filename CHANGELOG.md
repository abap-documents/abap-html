# Changelog

## 0.3.1

Fix: `text_lines` splits a text with Windows line ends (CR LF) without leaving the carriage return in each paragraph. The public methods are described in ABAP Doc, including what `button`, `image` and `chart` do with a value they do not accept.

Fix: a line break in a paragraph, a table cell, or the introduction, a row or the footer of `report` was lost in the browser and in mail. It is a `<br>` now.

Fix the look in Outlook. The cells of `grid` and `report` carry the font and the color themselves, because a table there does not take them from the text around it. A `button` is a table cell with the color of the theme, because Outlook gives a link no padding, and its text is not underlined. Migration: two buttons in a row stand below each other.

## 0.3.0

Compose resolved text and responsive charts without installing additional dependencies.

## 0.2.0

Add chainable report components, responsive inline styles and full-page output.

## 0.1.0

An HTML report template with encoded fields, optional content and inline table styles.

This is the first tagged version. There is no earlier tagged API to migrate from.

## API and update policy

Start with zabapdoc_cl_adoc_html. Public methods and types documented for these entry points and the objects they return are the supported integration surface. Context copies, test classes, demos and build scripts are internal.

Versions follow Semantic Versioning. During 0.x, incompatible API changes require a minor version bump and migration notes. Patches retain the documented API. From 1.0, incompatible changes require a major version bump. Pin a tag when installing with abapGit.

Install a release by its tag `vX.Y.Z`, or by `vX.Y.Z-702` for the matching generated 7.02 source. The build checks syntax and runs transpiled ABAP Unit tests. SAP system activation and runtime behavior are unverified.
