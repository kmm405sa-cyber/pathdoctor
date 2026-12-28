# pathdoctor

A tiny, zero-dependency **PowerShell** diagnostic tool that finds missing, duplicate, and empty entries in your `PATH` — and shows which executable wins when multiple copies shadow each other.

## Usage
```powershell
./pathdoctor.ps1
./pathdoctor.ps1 -CommandName python
```

## Run Tests
```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File .\test.ps1
```

## License
MIT License. See [LICENSE](LICENSE).
