import os
import re
import pandas as pd
from PyPDF2 import PdfReader

# ══════════════════════════════════════════════════════════════════════
# CAMINHOS AUTOMÁTICOS — funciona em qualquer computador/usuário
# ══════════════════════════════════════════════════════════════════════
BASE       = os.path.join(os.path.expanduser("~"), "SME")
PASTA_PDFS = os.path.join(BASE, "GRN_GRU_PCM", "RAs")

def main():
    print("=" * 56)
    print("  EXTRATOR DE DADOS DAS RAs – SIAFI")
    print(f"  Usuario: {os.path.basename(os.path.expanduser('~'))}")
    print(f"  Pasta: {PASTA_PDFS}")
    print("=" * 56)

    if not os.path.exists(PASTA_PDFS):
        print(f"\nERRO: Pasta nao encontrada:\n   {PASTA_PDFS}")
        print(f"   Verifique se a pasta SME esta em: {BASE}")
        input("\nPressione Enter para fechar...")
        return

    arquivos = sorted([f for f in os.listdir(PASTA_PDFS) if f.lower().endswith(".pdf")])
    total = len(arquivos)

    if total == 0:
        print("\nNenhum PDF encontrado na pasta de RAs.")
        print(f"Verifique se os arquivos estao em:\n   {PASTA_PDFS}")
        input("\nPressione Enter para fechar...")
        return

    print(f"\n  {total} PDFs encontrados. Iniciando extracao...\n")

    dados    = []
    contador = 0
    erros    = []

    for arquivo in arquivos:
        contador += 1
        prefixo = f"[{contador}/{total}]"
        print(f"{prefixo} Processando: {arquivo}")

        caminho = os.path.join(PASTA_PDFS, arquivo)

        try:
            reader = PdfReader(caminho)
            texto  = ""
            for page in reader.pages:
                texto += page.extract_text() + "\n"

            recolhedor_match = re.search(r"RECOLHEDOR\s*:\s*(\d+)\s*-\s*(.+)", texto)
            if not recolhedor_match:
                print(f"  IGNORADO: Recolhedor nao encontrado")
                erros.append(arquivo)
                continue

            numero_doc = recolhedor_match.group(1)
            nome       = recolhedor_match.group(2).strip()

            if len(numero_doc) != 11:
                print(f"  IGNORADO: CNPJ detectado")
                continue

            cpf = numero_doc

            comp_match  = re.search(r"COMPETENCIA\s*:\s*([A-Za-z]{3}\d{2})", texto)
            competencia = comp_match.group(1) if comp_match else ""

            valor_match = re.search(r"VALOR TOTAL\s*:\s*([\d\.,]+)", texto)
            if not valor_match:
                valor_match = re.search(r"VALOR DOCUMENTO\s*:\s*([\d\.,]+)", texto)
            valor = valor_match.group(1) if valor_match else ""

            data_match = re.search(r"DATA EMISSAO\s*:\s*(\d{2}[A-Za-z]{3}\d{2})", texto)
            if not data_match:
                data_match = re.search(r"DO DIA:\s*(\d{2}[A-Za-z]{3}\d{2})", texto)
            data_pagamento = data_match.group(1) if data_match else ""

            numero_match = re.search(r"NUMERO\s*:\s*(\d{4}RA\d+)", texto)
            numero       = numero_match.group(1) if numero_match else ""

            dados.append({
                "Arquivo":        arquivo,
                "Numero RA":      numero,
                "Nome":           nome,
                "CPF":            cpf,
                "Competencia":    competencia,
                "Valor":          valor,
                "Data Pagamento": data_pagamento
            })

            print(f"  OK — {nome} | {numero} | {valor}")

        except Exception as e:
            print(f"  ERRO: {e}")
            erros.append(arquivo)

    df    = pd.DataFrame(dados)
    saida = os.path.join(PASTA_PDFS, "dados_extraidos.xlsx")
    df.to_excel(saida, index=False)

    print(f"\n{'='*56}")
    print(f"  EXTRACAO CONCLUIDA!")
    print(f"  Total PDFs:   {total}")
    print(f"  Extraidos OK: {len(dados)}")
    print(f"  Com erro:     {len(erros)}")
    print(f"  Arquivo salvo: dados_extraidos.xlsx")

    if erros:
        print(f"\n  Arquivos com erro:")
        for e in erros:
            print(f"  - {e}")

    print(f"{'='*56}\n")
    input("Pressione Enter para fechar...")

if __name__ == "__main__":
    main()
