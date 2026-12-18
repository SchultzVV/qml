# QML — laboratório de Quantum Machine Learning

Apostila e laboratório de pesquisa sobre treinabilidade de circuitos variacionais: parameter-shift, VQE, simetrias e álgebras de Lie dinâmicas, barren plateaus, canais de Kraus e dissipação projetada. A questão central e a hipótese falsificável estão no início e na seção 7 do notebook.

O idioma do projeto é português (texto, nomes de variáveis e mensagens).

## Onde está cada coisa

- `Quantum_Machine_Learning_Laboratorio.ipynb`: teoria e experimentos A–K, já executado, com saídas.
- `Infraestrutura.ipynb`: instala e verifica o ambiente (versões contra o `poetry.lock`, 12 testes de simuladores, credenciais de IBM e AWS).
- `AVALIACAO_E_ESTADO_DA_ARTE.md`: leitura crítica dos resultados e revisão bibliográfica por experimento.
- `bibliografia/`: 60 PDFs do arXiv; `README.md` indexa por experimento, `metadados.json` traz autores e DOI.
- `resultados/`: métricas em formato longo (`n, L, J, h, p, gamma, seed, braco, metrica, valor`), checagens e ambiente.
- `figuras/`: PNGs gerados pelo notebook.

## Ambiente

Python 3.12 com Poetry (`pyproject.toml`, versões exatas em `poetry.lock`, ambiente em `.venv/`). O Mitiq 1.1 só declara suporte a 3.11 e 3.12; não suba a versão do Python sem conferir isso.

```bash
make instalar   # poetry install --with notebook,hardware
make infra      # executa Infraestrutura.ipynb: versões, simuladores, credenciais
```

Grupos de dependências: principal (simulação), `notebook` (Jupyter) e `hardware` (Qiskit, Braket, Mitiq). Para mudar uma dependência, edite o `pyproject.toml`, rode `poetry lock` e `make instalar`, e depois `make infra`.

## Execução

```bash
make smoke      # cerca de 1,5 min, para testar mudanças
make piloto     # padrão, cerca de 15 min em 16 núcleos, menos de 1 GiB de RAM
make escala     # mais qubits, amostras e sementes; ainda não foi executado
```

Cada alvo executa o notebook no lugar com `QML_MODO` definido. Os tamanhos de cada modo ficam no dicionário `CFG` da célula de configuração (seção 0).

## Convenções

- Qubit 0 é o bit mais significativo, como no PennyLane; `kron(A, B)` põe `A` no qubit 0.
- O ansatz é `exp(-iβ ΣX) exp(-iγ ΣZZ)`. No PennyLane isso é `IsingZZ(2γ)` e `RX(2β)`: os ângulos carregam fator 2.
- Parâmetros têm forma `(L, 2)`, com `params[l] = (γ_l, β_l)`.
- Braços: A (ideal), B (descoerência ZZ, `p`), C (B + bomba de Bell, `γ`), C0 (só a bomba). Cada braço tem cor fixa em `COR_BRACO`.
- Toda previsão analítica é conferida com `checar(...)`. As fatais são identidades matemáticas e interrompem a execução; as demais são empíricas.
- Toda métrica passa por `registrar(...)` e vai para `resultados/`.
- `CadeiaAberta` (célula H) é o simulador de matriz densidade de referência, com gradiente pelo método adjunto. Ele é validado contra o `default.mixed`; mantenha essa validação ao alterá-lo.
- A energia fundamental exata serve só de referência de avaliação, nunca de entrada do modelo.
- Não preencher gráficos nem tabelas com números que não saíram de uma execução.

## Estado

Concluído: experimentos A–K em simulação clássica exata, avaliação e revisão bibliográfica.

Falta:

- Execução em hardware (IBM Quantum ou Amazon Braket). Os pacotes já estão instalados, mas não há credenciais configuradas. O braço C exige ancilla com reset no meio do circuito.
- Modo `escala` e tamanhos acima de 8 qubits em matriz densidade.
- Ensaio da apresentação oral (seção 9 do notebook).

## Cuidados

- `bibliografia/` tem 107 MB de preprints; a redistribuição pública depende da licença de cada artigo. Mantenha o repositório privado ou remova a pasta antes de torná-lo público.
- Uma chamada ao PennyLane custa cerca de 25 ms de sobrecarga fixa, qualquer que seja o tamanho. Laços de otimização longos devem usar o simulador próprio.
