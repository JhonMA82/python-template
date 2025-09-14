# setup_python.ps1
param(
    [string]$ProjectName = "mi-proyecto"
)

Write-Host "🚀 Creando proyecto Python: $ProjectName" -ForegroundColor Green

# Instalar uv si no existe
if (!(Get-Command uv -ErrorAction SilentlyContinue)) {
    Write-Host "❌ Instalando uv..." -ForegroundColor Red
    irm https://astral.sh/uv/install.ps1 | iex
    # Reiniciar PowerShell o agregar al PATH
    $env:PATH += ";$env:LOCALAPPDATA\Programs\uv"
}

# Crear proyecto con uv
uv init --package $ProjectName
Set-Location $ProjectName

# Configuración básica
Add-Content -Path "pyproject.toml" -Value @"

[tool.ruff]
line-length = 88
target-version = "py38"
src = ["src"]

[tool.ruff.lint]
select = ["E", "W", "F", "I", "N", "UP", "S", "B", "C4"]
ignore = ["E501", "S101"]

[tool.mypy]
python_version = "3.8"
disallow_untyped_defs = true
warn_return_any = true

[tool.pytest.ini_options]
testpaths = ["tests"]
addopts = ["--cov=src", "--cov-fail-under=80"]
"@

# Crear archivos básicos
$mainContent = @"
"""Main module following Python modern standards."""

from __future__ import annotations

import asyncio
from typing import Any


async def main() -> dict[str, Any]:
    """Main application entry point.
    
    Returns:
        Dictionary with application status
    """
    return {"status": "success", "message": "Application running"}


if __name__ == "__main__":
    result = asyncio.run(main())
    print(result)
"@

$testContent = @"
"""Tests for main module."""

import pytest

from $($ProjectName -replace '-', '_').main import main


@pytest.mark.asyncio
async def test_main():
    """Test main function returns expected structure.""" 
    result = await main()
    
    assert isinstance(result, dict)
    assert "status" in result
    assert result["status"] == "success"
"@

Set-Content -Path "src/$($ProjectName -replace '-', '_')/main.py" -Value $mainContent
Set-Content -Path "tests/test_main.py" -Value $testContent
New-Item -Path "src/$($ProjectName -replace '-', '_')/py.typed" -ItemType File

# Instalar dependencias
uv add --dev ruff mypy pytest pytest-cov pytest-asyncio

Write-Host "✅ Proyecto $ProjectName creado exitosamente!" -ForegroundColor Green
Write-Host "📋 Ejecutar: code . para abrir en VS Code" -ForegroundColor Cyan
