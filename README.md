# Automação de Comprovantes e Prestação de Contas

Conjunto de scripts para apoiar duas etapas de um fluxo de trabalho: automatizar a obtenção de comprovantes em PDF e consolidar informações desses documentos em uma planilha Excel.

O projeto utiliza **AutoHotkey** para automação da interface no Windows e **Python** para leitura dos PDFs e extração dos dados.

> **Atenção:** este repositório contém ferramentas auxiliares. Não substitui os procedimentos, conferências ou aprovações oficiais. Utilize os scripts somente em ambiente autorizado e revise os resultados antes de empregá-los em uma prestação de contas.

## Estrutura do projeto

```text
automacao-prestacao-contas/
├── README.md
├── .gitignore
├── requirements.txt
├── 01_automacao_download/
│   └── baixar_comprovantes.ahk
└── 02_extracao_dados/
    └── extrair_dados.py
```

## 1. Automação da obtenção dos comprovantes

**Arquivo:** `01_automacao_download/baixar_comprovantes.ahk`

Script AutoHotkey para automatizar tarefas repetitivas na interface utilizada para consultar e imprimir os documentos em PDF.

### Requisitos

- Windows;
- AutoHotkey **v1.1** (o script utiliza a sintaxe da versão 1; não é compatível diretamente com AutoHotkey v2);
- acesso autorizado ao ambiente e aos sistemas necessários;
- aplicativo de impressão em PDF instalado e configurado.

### Configuração

Antes de executar, confira no código as configurações do processamento, especialmente a variável que define a quantidade de documentos a percorrer. Essa quantidade precisa corresponder ao movimento do período.

Confira também se o aplicativo de impressão em PDF está configurado para salvar os arquivos na pasta esperada. Faça um teste com poucos documentos antes de executar um lote completo.

## 2. Extração dos dados dos PDFs

**Arquivo:** `02_extracao_dados/extrair_dados.py`

O script procura arquivos PDF na pasta abaixo, dentro do perfil do usuário do Windows:

```text
%USERPROFILE%\SME\GRN_GRU_PCM\RAs
```

Para cada PDF, tenta extrair as seguintes informações:

- nome do recolhedor;
- CPF, quando identificado como um número de 11 dígitos;
- número da RA;
- competência;
- valor;
- data de pagamento/emissão;
- nome do arquivo de origem.

Ao final, gera `dados_extraidos.xlsx` na mesma pasta dos PDFs e informa os arquivos que não conseguiu processar.

### Requisitos

- Python instalado no Windows;
- bibliotecas listadas em `requirements.txt`.

### Instalação das bibliotecas

Abra o Prompt de Comando na pasta do projeto e execute:

```bash
py -m pip install -r requirements.txt
```

### Execução

1. Coloque os PDFs na pasta `%USERPROFILE%\SME\GRN_GRU_PCM\RAs`.
2. No Prompt de Comando, a partir da pasta do projeto, execute:

```bash
py 02_extracao_dados/extrair_dados.py
```

3. Confira o arquivo `dados_extraidos.xlsx` gerado na pasta dos PDFs.

## Fluxo de utilização

1. Executar a automação AutoHotkey no ambiente autorizado para obter os comprovantes em PDF.
2. Conferir se os arquivos foram salvos corretamente na pasta de trabalho.
3. Executar o extrator Python.
4. Revisar a planilha gerada e conferir os dados com os documentos originais.

## Limitações e conferências

- A extração depende de o PDF conter texto selecionável. PDFs digitalizados como imagem podem exigir OCR e não são garantidos por esta versão.
- Os campos são identificados por padrões de texto; alterações no leiaute dos documentos podem exigir ajustes no código.
- Documentos sem os campos esperados ou com falha de leitura podem não ser incluídos na planilha. Consulte as mensagens exibidas durante a execução e confira os arquivos originais.
- A quantidade de documentos processados pela automação AutoHotkey deve ser conferida e ajustada para cada execução, conforme a configuração atual do script.
- A planilha gerada é um apoio à conferência; valide valores, identificadores, datas e nomes antes de utilizá-la.

## Proteção de dados e segurança

**Não publique neste repositório documentos reais nem dados pessoais ou institucionais.** Não envie comprovantes PDF, planilhas geradas, listas de CPFs, nomes de contribuintes, capturas de tela de sistemas, credenciais, tokens, arquivos de configuração ou registros de execução que contenham informações protegidas.

O arquivo `.gitignore` ajuda a evitar que alguns desses arquivos sejam adicionados por engano, mas não substitui a conferência antes de cada envio ao GitHub. Se um arquivo sensível já tiver sido enviado, apagá-lo da pasta não necessariamente o remove do histórico do Git.

Antes de tornar o repositório público, confirme que a divulgação do código e dos procedimentos automatizados é permitida pela organização responsável.

## Tecnologias

- AutoHotkey v1.1
- Python
- pandas
- PyPDF2
- openpyxl
