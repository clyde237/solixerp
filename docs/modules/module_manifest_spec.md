# Module manifest spec

Each business module must provide `manifest.json`:

```json
{
  "name": "sales",
  "display_name": "Sales",
  "version": "0.1.0",
  "depends": ["core"],
  "installable": true
}
```
