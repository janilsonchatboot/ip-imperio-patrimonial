#!/usr/bin/env python3
"""
Conversor CLI: CSV → JSON para dados de balanceamento do IP
Uso: python3 scripts/tools/csv2json.py <input.csv> <output.json>
"""

import csv
import json
import sys
from pathlib import Path


def convert_csv_value(value: str):
    normalized = value.strip()
    lowered = normalized.lower()

    if lowered == "true":
        return True
    if lowered == "false":
        return False
    if normalized == "":
        return ""
    if normalized.isdigit() or (normalized.startswith('-') and normalized[1:].isdigit()):
        return int(normalized)

    try:
        return float(normalized)
    except ValueError:
        return value


def csv_to_json(csv_file: str, json_file: str) -> bool:
    """
    Converter CSV para JSON.
    
    Args:
        csv_file: caminho do arquivo CSV
        json_file: caminho do arquivo JSON de saída
    
    Returns:
        True se sucesso, False se erro
    """
    try:
        data = []
        with open(csv_file, 'r', encoding='utf-8') as f:
            reader = csv.DictReader(f)
            for row in reader:
                # Converter tipos numéricos automaticamente
                converted_row = {}
                for key, value in row.items():
                    converted_row[key] = convert_csv_value(value)
                data.append(converted_row)
        
        with open(json_file, 'w', encoding='utf-8') as f:
            json.dump(data, f, indent=2, ensure_ascii=False)
        
        print(f"✓ Convertido: {csv_file} → {json_file}")
        return True
    
    except FileNotFoundError:
        print(f"✗ Erro: arquivo '{csv_file}' não encontrado")
        return False
    except Exception as e:
        print(f"✗ Erro: {e}")
        return False


def batch_convert(input_dir: str = "data/balance", output_dir: str = "data/balance/json") -> bool:
    """
    Converter todos os CSVs de um diretório para JSON.
    
    Args:
        input_dir: diretório com arquivos CSV
        output_dir: diretório de saída para JSONs
    """
    input_path = Path(input_dir)
    output_path = Path(output_dir)
    
    if not input_path.exists():
        print(f"✗ Diretório '{input_dir}' não encontrado")
        return False
    
    output_path.mkdir(parents=True, exist_ok=True)
    
    csv_files = sorted(input_path.glob("*.csv"))
    if not csv_files:
        print(f"✗ Nenhum arquivo CSV encontrado em '{input_dir}'")
        return False
    
    success_count = 0
    print(f"Convertendo {len(csv_files)} arquivo(s)...")
    for csv_file in csv_files:
        json_file = output_path / f"{csv_file.stem}.json"
        if csv_to_json(str(csv_file), str(json_file)):
            success_count += 1
            print(f"  ✓ {csv_file.name} → {json_file.name}")
        else:
            print(f"  ✗ Falha ao converter {csv_file.name}")

    return success_count == len(csv_files)


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Uso:")
        print("  python3 scripts/tools/csv2json.py <input.csv> <output.json>")
        print("  python3 scripts/tools/csv2json.py --batch")
        print("\nExemplo:")
        print("  python3 scripts/tools/csv2json.py data/balance/upt.csv data/balance/json/upt.json")
        print("  python3 scripts/tools/csv2json.py --batch (converte todos os CSVs)")
        sys.exit(1)
    
    if sys.argv[1] == "--batch":
        sys.exit(0 if batch_convert() else 1)
    else:
        if len(sys.argv) < 3:
            print("Erro: forneça arquivo de entrada e saída")
            sys.exit(1)
        
        success = csv_to_json(sys.argv[1], sys.argv[2])
        sys.exit(0 if success else 1)
