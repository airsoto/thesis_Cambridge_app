# Cambridge Theses

An independent iPhone app for browsing doctoral theses from [Apollo](https://www.repository.cam.ac.uk/), the University of Cambridge repository. It includes a preview catalogue of 20 records.

The app supports the original PDF, continuous and paginated reflowed text, reading progress, favourites, bookmarks, notes, offline downloads and APA and BibTeX citation export. The interface uses British English. The abstract and current PDF page can be sent in excerpts to Google Translate for Spanish translation in the browser after the reader confirms. Scanned pages require a text layer for this feature.

## Catalogue

Keep the Cambridge identifiers from the exporter so favourites and reading positions survive catalogue updates. Once the full export is available, check the [Apollo reuse terms](https://www.repository.cam.ac.uk/info/data-reuse) and package the records with a higher catalogue version:

```sh
python3 scripts/prepare_catalog.py /path/to/tesis_cambridge_completo.json --version 2
python3 scripts/verify_catalog.py CambridgeTheses/Resources
```

The package stores records and PDF links. The app fetches PDFs from Apollo when a reader opens or downloads them. Use the same versioned catalogue on the default branch and in the app bundle.

## iOS build and distribution

- Minimum iOS version: 17.0. App version: 1.0.
- Bundle ID: `es.angelsoto.cambridgetheses`.
- In Apple Developer, register an explicit iOS App ID for that bundle ID. In App Store Connect, create a separate app record with English (UK) as the primary language and use a unique SKU such as `cambridge-theses-ios`.
- In Codemagic, add this GitHub repository as a new app and run **Cambridge Theses - iOS Simulator** first. This workflow builds without signing and verifies the bundled catalogue.
- Before running **Cambridge Theses - TestFlight**, select your App Store Connect integration in `codemagic.yaml` and add a distribution certificate and App Store provisioning profile that match the new bundle ID. The integration currently uses the name from the UCM workflow, `Codemagic AJC Player`. Check that it belongs to the correct team and has access to the new app. Uploads go to App Store Connect. TestFlight group distribution and App Store review submission are disabled in the workflow.
- Host the privacy policy at a public URL for the App Store listing. Review the App Privacy answers, support URL and listing name before submission.

See [Apple Developer App ID registration](https://developer.apple.com/help/account/identifiers/register-an-app-id/), [App Store Connect app records](https://developer.apple.com/help/app-store-connect/create-an-app-record/add-a-new-app/) and [Codemagic iOS signing](https://docs.codemagic.io/yaml-code-signing/signing-ios/).
