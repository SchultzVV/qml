# Avaliação dos experimentos e estado da arte

Este documento lê criticamente os resultados dos experimentos A–K do notebook `Quantum_Machine_Learning_Laboratorio.ipynb` e situa cada um na literatura. Os artigos citados estão em [`bibliografia/`](bibliografia/README.md); cada citação aponta para o PDF e o ano é o do preprint no arXiv.

Todos os números vêm da execução em modo `piloto` de 17/12/2026 (Python 3.12.16, PennyLane 0.45.1, semente 20261217), gravada em `resultados/`. São resultados de simulação clássica exata, salvo onde se indica o uso de shots. Nada foi executado em hardware quântico.

## Síntese

- **As 61 checagens numéricas passaram**: 55 são identidades matemáticas da apostila, conferidas a 1e-9 ou melhor, e 6 são empíricas.
- **A hipótese da seção 7 não se sustentou no regime piloto.** Com `p=0,05` e `γ=0,1`, a bomba de Bell (braço C) reduziu o gradiente inicial em relação ao braço ruidoso B em todas as 6 configurações e piorou o gap final em 3 delas.
- **No regime profundo a bomba muda de papel.** A partir de L≈16, o gradiente da última camada satura no braço C e continua caindo exponencialmente no braço B. O gradiente da primeira camada cai mais depressa em C do que em B. O circuito fica treinável, mas efetivamente raso.
- **O braço ideal A não tem barren plateau**, como a álgebra de Lie prevê: a dimensão da álgebra é `n²` e a variância cai devagar (fator 3,9 entre 2 e 12 qubits).
- **O toy model global expõe um problema de medição**: a variância é dominada por eventos raros, e o gradiente típico cai como `4⁻ⁿ`, bem mais rápido que o RMS.
- **O ansatz genérico RY+CZ é limitado por expressividade, não por otimização**: a variedade de estados tem dimensão `n(n+1)/2` em qualquer profundidade.

## A. Gradiente espectral

**O que o script faz.** Compara derivada analítica, diferença finita central e parameter-shift para `⟨Z⟩` após `R_Y(θ)`. Testa a regra de quatro avaliações para o espectro `{−1, 0, 1}`, primeiro em um polinômio trigonométrico e depois em um circuito de dois qubits com gerador `diag(−1, 0, 1, 0)`. Por fim estima a derivada com 100, 1.000 e 10.000 shots.

**Resultado.**

| Quantidade | Valor |
|---|---|
| Erro máximo do parameter-shift | 1,1e-16 |
| Melhor erro da diferença finita (ε=1e-5) | 5,4e-11 |
| Erro da regra de 4 avaliações no circuito de 3 autovalores | 1,3e-15 |
| Erro da regra de 2 avaliações no mesmo circuito | 1,27 |
| Desvio-padrão medido sobre o previsto, parameter-shift (100, 1.000, 10.000 shots) | 1,03; 1,03; 0,95 |
| Desvio-padrão da diferença finita (ε=0,1) sobre o do parameter-shift | 16 a 17 vezes |

O espectro de Fourier do circuito de três autovalores contém só as frequências 0, 1 e 2 (demais coeficientes abaixo de 1e-16).

**Avaliação.** As duas regras são exatas à precisão de máquina e a regra errada falha por um valor da ordem do próprio sinal, o que confirma que a identidade depende do espectro do gerador. Com shots, o erro do parameter-shift segue `1/√N` dentro de 5%. A diferença finita com ε=0,1 paga um fator `1/ε` no ruído. Seu viés teórico (1,4e-3) não foi resolvido com 400 repetições.

**Estado da arte.** A regra para rotações de Pauli aparece em [Mitarai et al. (2018)](bibliografia/2018_Mitarai_1803.00745.pdf) e foi formalizada para portas com dois autovalores em [Schuld et al. (2018)](bibliografia/2018_Schuld_1811.11184.pdf). [Crooks (2019)](bibliografia/2019_Crooks_1905.13311.pdf) trata portas compostas por decomposição. [Banchi e Crooks (2020)](bibliografia/2020_Banchi_2005.10299.pdf) estende a regra a evoluções hamiltonianas gerais com uma versão estocástica. [Wierichs et al. (2021)](bibliografia/2021_Wierichs_2107.12390.pdf) dá a construção geral por frequências que este experimento reproduz, com `2R` avaliações para `R` frequências, e mostra como reduzir o custo. [Mari et al. (2020)](bibliografia/2020_Mari_2008.06517.pdf) analisa derivadas de ordem superior e mostra que, sob ruído de shots, a diferença finita com passo otimizado pode competir com o shift. [Sweke et al. (2019)](bibliografia/2019_Sweke_1910.01155.pdf) prova que estimadores não enviesados com poucos shots bastam para a descida estocástica convergir, e [Kübler et al. (2019)](bibliografia/2019_Kubler_1909.09083.pdf) adapta o número de shots ao longo do treino. Em simuladores, o padrão é a diferenciação adjunta de [Jones e Gacon (2020)](bibliografia/2020_Jones_2009.02823.pdf), usada aqui nas células F, H, I e J.

**Próximo passo.** Em hardware, medir a razão sinal-ruído do shift contra a diferença finita com passo otimizado, que é a comparação justa segundo [Mari et al. (2020)](bibliografia/2020_Mari_2008.06517.pdf).

## B. VQE de um qubit

**O que o script faz.** Minimiza `E(θ) = cos θ + sin θ` para `H = X + Z` por descida de gradiente com parameter-shift, a partir de `θ=π` com `η=0,2`.

**Resultado.** O erro final é 2,2e-16 e o limiar de 1e-6 é atingido na iteração 20. A taxa de contração medida (0,7172) coincide com `|1 − η√2|`. O primeiro passo reproduz `E₁ = −1,178736`. Iniciando exatamente no máximo `θ=π/4`, o gradiente é 5,6e-17 e a energia não se move.

**Avaliação.** O experimento valida a cadeia circuito, medição em duas bases, shift e otimizador. Ele não diz nada sobre dificuldade: uma paisagem senoidal de um parâmetro não tem mínimos locais. Em hardware são 6 circuitos por iteração (2 bases, 3 ângulos).

**Estado da arte.** O VQE foi proposto e demonstrado em [Peruzzo et al. (2013)](bibliografia/2013_Peruzzo_1304.3061.pdf) e sua teoria organizada em [McClean et al. (2015)](bibliografia/2015_McClean_1509.04279.pdf). [Kandala et al. (2017)](bibliografia/2017_Kandala_1704.05018.pdf) levou o método a moléculas pequenas e ímãs quânticos com ansatz hardware-efficient. As revisões [Tilly et al. (2021)](bibliografia/2021_Tilly_2111.05176.pdf) e [Cerezo et al. (2020)](bibliografia/2020_Cerezo_2012.09265.pdf) cobrem agrupamento de medições, ansätze e otimizadores. O gradiente natural quântico de [Stokes et al. (2019)](bibliografia/2019_Stokes_1909.02108.pdf) usa a métrica de Fubini–Study no lugar do passo euclidiano. Do lado negativo, [Bittel e Kliesch (2021)](bibliografia/2021_Bittel_2101.07267.pdf) mostra que o treinamento clássico é NP-difícil e [Anschuetz e Kiani (2022)](bibliografia/2022_Anschuetz_2205.05786.pdf) que paisagens rasas podem estar cheias de mínimos locais ruins mesmo sem barren plateaus.

**Próximo passo.** É o primeiro candidato para hardware: um qubit, dois circuitos por avaliação e resposta conhecida.

## C. Ising de dois qubits e simetria

**O que o script faz.** Verifica a paridade `P = X⊗X`, a redução ao setor `P=+1`, a álgebra `su(2)` gerada por `{YZ, ZZ, XI}` e as expressões de energia e gradiente do ansatz `exp(−iθ YZ/2)|Φ⁺⟩`. Compara com um ansatz genérico `RY–CNOT–RY`.

**Resultado.** Todas as identidades fecham a 1e-15. O ansatz simétrico (1 parâmetro) chega a `−√5` em 4 iterações de BFGS. O genérico (4 parâmetros) também chega, em 11 iterações, com erro entre 4e-14 e 5e-11 em 10 inícios, e termina com `⟨P⟩=1` sem que a simetria tenha sido imposta.

**Avaliação.** Em dois qubits a simetria compra economia de parâmetros, não precisão. O ganho real aparece em escala, no experimento G.

**Estado da arte.** [Seki et al. (2019)](bibliografia/2019_Seki_1912.13146.pdf) restaura simetrias por projeção no VQE, e [Gard et al. (2019)](bibliografia/2019_Gard_1904.10910.pdf) constrói circuitos que as preservam por desenho. [Meyer et al. (2022)](bibliografia/2022_Meyer_2205.06217.pdf) sistematiza portas equivariantes para aprendizado de máquina. O ansatz variacional hamiltoniano vem de [Wecker et al. (2015)](bibliografia/2015_Wecker_1507.08969.pdf) e foi estudado em detalhe em [Wiersema et al. (2020)](bibliografia/2020_Wiersema_2008.02941.pdf).

## D. Custo global contra custo local

**O que o script faz.** Amostra 1 milhão de vetores de ângulos por tamanho (10 sementes de 100 mil) para o estado produto e compara a variância do gradiente com as fórmulas exatas, de 2 a 24 qubits.

**Resultado.**

| Quantidade | Medido | Previsto |
|---|---|---|
| Inclinação log-log da variância local | −2,0000 ± 0,0003 | −2 |
| Inclinação semilog da variância global (n ≤ 12) | −0,985 ± 0,003 | ln(3/8) = −0,981 |
| Inclinação semilog da mediana de \|∂L_G\| | −1,383 | −2 ln 2 = −1,386 |
| Razão variância amostral / exata em n=20 | 0,59 | 1 |

**Avaliação.** As fórmulas da apostila se confirmam onde a estimativa é confiável. O ponto mais útil é onde ela deixa de ser. A curtose do gradiente global cresce como `1,5 · 1,94ⁿ⁻¹`, de modo que o erro relativo da variância amostral com 1 milhão de amostras passa de 5% em n=12 para 68% em n=20 e 257% em n=24. Em n=20 a estimativa saiu 41% abaixo do valor exato, dentro do erro previsto.

A variância é dominada por eventos raros. O gradiente típico cai como `4⁻ⁿ` (taxa −1,386 por qubit), muito mais depressa que o RMS (−0,490 por qubit). Para quem treina, a mediana é a grandeza relevante, e ela é pior do que a variância sugere.

**Estado da arte.** Barren plateaus foram identificados em [McClean et al. (2018)](bibliografia/2018_McClean_1803.11173.pdf) para circuitos aleatórios profundos. [Cerezo et al. (2020)](bibliografia/2020_Cerezo_2001.00550.pdf) mostrou a dependência com a localidade do custo; este toy model é essencialmente o exemplo introdutório daquele artigo. [Uvarov e Biamonte (2020)](bibliografia/2020_Uvarov_2011.10530.pdf) chega à mesma conclusão por outro caminho. [Holmes et al. (2021)](bibliografia/2021_Holmes_2101.02138.pdf) liga expressividade à magnitude do gradiente, [Napp (2022)](bibliografia/2022_Napp_2203.06174.pdf) quantifica o efeito por passeios aleatórios e [Arrasmith et al. (2020)](bibliografia/2020_Arrasmith_2011.12245.pdf) mostra que otimizadores sem gradiente não escapam. A revisão [Larocca et al. (2024)](bibliografia/2024_Larocca_2405.00781.pdf) unifica as causas conhecidas como concentração por maldição da dimensionalidade.

**Próximo passo.** Reportar sempre mediana e quantis junto da variância nos experimentos de escala.

## E. Canais de Kraus em dois qubits

**O que o script faz.** Valida o canal de descoerência `ZZ` e o amplitude damping como canais CPTP, compara a matriz densidade analítica com o `default.mixed` do PennyLane e testa o parameter-shift em `θ` com `p` fixo.

**Resultado.** Matriz densidade, energia, gradiente, coerência e paridade coincidem com as expressões analíticas a 1e-15. O mínimo de energia sobe de −2,236 (p=0) para −1,000 (p=0,5), e com `m=8` aplicações já está em −1,32 para p=0,05. A derivada em `p` é afim (`4h sin θ`); aplicar um shift de π/2 a `p` daria 5,60 em vez de 3,56.

**Avaliação.** A regra de shift continua exata para o parâmetro unitário quando o canal é fixo, e não se aplica ao parâmetro dissipativo. O exemplo mostra que o ruído apaga só a parte do gradiente que depende de coerência: a amplitude do gradiente vai de `√(J²+4h²)` a `J`, sem anular. Isso é atenuação, não barren plateau.

**Estado da arte.** [Wang et al. (2020)](bibliografia/2020_Wang_2007.14384.pdf) prova barren plateaus induzidos por ruído de Pauli local, com gradiente que decai exponencialmente na profundidade. [Franca e Garcia-Patron (2020)](bibliografia/2020_Franca_2009.05532.pdf) limita o que algoritmos de otimização ruidosos podem alcançar por desigualdades entrópicas. [Schumann et al. (2023)](bibliografia/2023_Schumann_2310.08405.pdf) estende o resultado a mapas CPTP arbitrários sob hipóteses de shift ou de 2-design. O caso não unital é diferente: [Fefferman et al. (2023)](bibliografia/2023_Fefferman_2306.16659.pdf) mostra que circuitos aleatórios com ruído não unital nunca anticoncentram, [Singkanipa e Lidar (2024)](bibliografia/2024_Singkanipa_2402.08721.pdf) trata mapas contrativos em Hilbert–Schmidt (que incluem amplitude damping) e introduz os conjuntos-limite induzidos por ruído, e [Mele et al. (2024)](bibliografia/2024_Mele_2403.13927.pdf) prova ausência de barren plateaus para custos locais sob ruído não unital, ao preço de o circuito se tornar efetivamente raso e simulável classicamente em média.

## F. Ising de n qubits e ansatz

**O que o script faz.** Constrói `H_n` em strings de Pauli e em matriz esparsa, valida a ordem dos operadores e o fator 2 dos ângulos do ansatz hamiltoniano (HVA) e compara HVA com dois ansätze genéricos por gap, infidelidade e dimensão local da variedade de estados (posto do jacobiano).

**Resultado** (h=1, melhor de 4 inícios aleatórios).

| n | Ansatz | Camadas | Parâmetros | Dimensão local | Gap por qubit | Infidelidade |
|---|---|---|---|---|---|---|
| 4 | HVA | 2 | 4 | 4 | 9,5e-3 | 1,2e-2 |
| 4 | HVA | 4 | 8 | 8 | 6,7e-16 | 1,1e-15 |
| 4 | RY+CZ | 2 e 4 | 12 e 20 | 10 | 6,1e-3 | 6,7e-3 |
| 4 | RY·RZ+CZ | 4 | 40 | 30 | 2,3e-12 | 2,1e-12 |
| 6 | HVA | 3 | 6 | 6 | 7,5e-3 | 1,9e-2 |
| 6 | HVA | 6 | 12 | 12 | 1,5e-3 | 2,6e-3 |
| 6 | RY+CZ | 3 e 6 | 24 e 42 | 21 | 1,0e-2 | 2,3e-2 |
| 6 | RY·RZ+CZ | 6 | 84 | 84 | 3,9e-5 | 5,1e-5 |

**Avaliação.** Três leituras.

- O HVA com `L=n` e 8 parâmetros prepara o fundamental de 4 qubits à precisão de máquina. Com `L=n/2` não basta na cadeia aberta.
- O ansatz RY+CZ para no mesmo valor em qualquer profundidade e em todos os inícios. A dimensão local é 10 em n=4 e 21 em n=6, ou seja `n(n+1)/2`, abaixo dos 15 e 63 necessários para estados reais. É um teto de expressividade.
- Em n=6, o HVA com `L=6` ficou em 1,5e-3. O orçamento foi de 500 avaliações por início e 4 inícios, então não dá para separar mínimo local de otimização incompleta.

A comparação por número de parâmetros favorece o HVA com folga: 8 parâmetros contra 40 para a mesma precisão em n=4.

**Estado da arte.** O HVA descende do QAOA de [Farhi et al. (2014)](bibliografia/2014_Farhi_1411.4028.pdf) e foi proposto em [Wecker et al. (2015)](bibliografia/2015_Wecker_1507.08969.pdf). [Ho e Hsieh (2018)](bibliografia/2018_Ho_1803.00026.pdf) conjectura, com suporte numérico, que o fundamental do Ising transverso é preparado com fidelidade perfeita e custo linear no tamanho; o resultado observado aqui para a cadeia aberta é compatível com custo linear, mas exige mais camadas do que `n/2`. [Wiersema et al. (2020)](bibliografia/2020_Wiersema_2008.02941.pdf) mostra que o HVA tem paisagem favorável e fica quase sem armadilhas quando superparametrizado. [Larocca et al. (2021)](bibliografia/2021_Larocca_2105.14377.pdf) alerta que ansätze inspirados no problema não escapam sempre de barren plateaus: depende da álgebra gerada. [Kandala et al. (2017)](bibliografia/2017_Kandala_1704.05018.pdf) é a referência do ansatz hardware-efficient.

**Próximo passo.** Repetir n=6 e n=8 com mais inícios e com o simulador próprio, já que cada chamada ao PennyLane custa cerca de 25 ms de sobrecarga fixa.

## G. Álgebra de Lie dinâmica e seleção adaptativa

**O que o script faz.** Calcula o fecho por comutadores com teste de independência linear por projeção ortogonal (tolerância 1e-9) e cruza o resultado com `qml.lie_closure`. Depois roda uma seleção adaptativa de operadores em 4 qubits com um pool que preserva a paridade.

**Resultado.**

| Geradores | n=2 | n=3 | n=4 | n=5 | n=6 | Conserva P |
|---|---|---|---|---|---|---|
| Compartilhados `{ΣX, ΣZZ}` | 4 | 9 | 16 | 25 | 36 | sim |
| Por termo `{X_i, Z_iZ_{i+1}}` | 6 | 15 | 28 | 45 | 66 | sim |
| Genéricos `{X_i, Y_i, Z_iZ_{i+1}}` | 15 | 63 | 255 | — | — | não |

A seleção adaptativa chega a erro de 1,8e-15 com 7 operadores do pool `{Y_iZ_j}`, depois de medir 96 gradientes de pool.

**Avaliação.** O conjunto por termo dá exatamente `n(2n−1)`, a dimensão de `so(2n)`, como esperado para férmions livres. O conjunto compartilhado, que é o do ansatz da seção 7, dá `n²`. O conjunto genérico satura `su(2ⁿ)`. Como o observável `H_n` é combinação dos próprios geradores, a teoria de Lie prevê variância polinomial para o braço A, o que o experimento I confirma.

A dimensão `n²` coincide com a de `u(n)`, mas a identificação da álgebra não foi verificada. A seleção adaptativa usa 7 parâmetros contra 8 do HVA, ao custo de 12 medições de pool por iteração.

**Estado da arte.** [Ragone et al. (2023)](bibliografia/2023_Ragone_2309.09342.pdf) e [Fontana et al. (2023)](bibliografia/2023_Fontana_2309.07902.pdf) provam que, quando o observável ou o estado inicial está na álgebra, a variância escala com o inverso da dimensão dela. [Wiersema et al. (2023)](bibliografia/2023_Wiersema_2309.05690.pdf) classifica as álgebras de cadeias de spin 2-locais invariantes por translação, incluindo o Ising transverso. [Diaz et al. (2023)](bibliografia/2023_Diaz_2310.11505.pdf) vai além dessa hipótese no caso de matchgates e mostra que a dimensão da álgebra deixa de ser a medida certa. A contrapartida está em [Goh et al. (2023)](bibliografia/2023_Goh_2308.01432.pdf) e [Cerezo et al. (2023)](bibliografia/2023_Cerezo_2312.09121.pdf): quando a álgebra é polinomial, a dinâmica é simulável classicamente, e muitos modelos sem barren plateau provado caem nesse caso. O ADAPT-VQE é de [Grimsley et al. (2018)](bibliografia/2018_Grimsley_1812.11173.pdf) e sua versão com pool de qubits de [Tang et al. (2019)](bibliografia/2019_Tang_1911.10205.pdf).

**Consequência para o projeto.** O braço A é treinável porque é simulável como férmions livres. Qualquer afirmação de vantagem quântica com esse ansatz está excluída de saída. Para estudar barren plateaus de expressividade é preciso outro ansatz.

## H. Os quatro braços de dinâmica

**O que o script faz.** Implementa um simulador de matriz densidade com gradiente adjunto exato para os braços A, B, C e C0 e o valida contra o PennyLane.

**Resultado.** Energia e gradiente coincidem com o `default.mixed` a 4e-16 e 3e-15, com parameter-shift por ocorrência a 2e-15 e com diferenças finitas a 4e-10. Traço, positividade e `⟨P⟩=1` se mantêm em todos os braços. Uma avaliação completa de energia e gradiente em n=8, L=4 custa cerca de 32 ms no braço A e 67 ms no braço C.

Pureza média em ângulos aleatórios (h=1, p=0,05, γ=0,1):

| n | L | B | C | C0 |
|---|---|---|---|---|
| 4 | 4 | 0,39 | 0,30 | 0,66 |
| 6 | 4 | 0,20 | 0,11 | 0,46 |
| 8 | 4 | 0,094 | 0,040 | 0,29 |

**Avaliação.** O simulador está correto e é rápido o bastante para o piloto. A tabela já antecipa o resultado central: em ângulos aleatórios a bomba de Bell reduz a pureza além do que o ruído faz sozinho. Longe do seu ponto fixo, ela age como mais uma fonte de descoerência.

O nível de ruído é alto. Com p=0,05 por ligação e por camada, o estado de 8 qubits perde 90% da pureza em 4 camadas.

**Estado da arte.** A preparação de estados por dissipação projetada vem de [Verstraete et al. (2008)](bibliografia/2008_Verstraete_0803.1447.pdf) e [Kraus et al. (2008)](bibliografia/2008_Kraus_0803.1463.pdf). [Sannia et al. (2023)](bibliografia/2023_Sannia_2310.15037.pdf) propõe perdas markovianas projetadas após cada camada para restaurar a treinabilidade e identifica a forma que a dissipação precisa ter; o canal deste notebook é um candidato didático e não segue aquela construção. [Mi et al. (2023)](bibliografia/2023_Mi_2304.13878.pdf) preparou estados de baixa energia do Ising transverso em até 49 qubits supercondutores por acoplamento a qubits auxiliares dissipativos, com fidelidade 0,86 em 18 qubits no ponto crítico. [Deshpande et al. (2024)](bibliografia/2024_Deshpande_2411.05760.pdf) mostra que circuitos com medições intermediárias e feedforward são expressivos e livres de barren plateaus. [Angrisani et al. (2025)](bibliografia/2025_Angrisani_2501.13101.pdf) dá um algoritmo clássico polinomial para valores esperados de circuitos típicos sob qualquer ruído local, inclusive não unital.

**Em hardware.** O canal `ZZ` se implementa por inserção aleatória da porta. A bomba de Bell exige uma ancilla com reset por ligação e por camada.

## I. Escala da variância do gradiente

**O que o script faz.** Estima `Var(∂L/∂γ₁)` com 100 inicializações uniformes por configuração para n=4, 6, 8, profundidades 1, 2, 4 e `L=n`, em 9 configurações de braço com ângulos pareados. Acrescenta um controle em vetor de estado até 12 qubits, ajustes de decaimento, o custo em shots e uma série em profundidade até 64 camadas.

**Resultado, série L=n.**

| n | A | B (p=0,05) | C (p=0,05, γ=0,1) | C0 (γ=0,1) |
|---|---|---|---|---|
| 4 | 0,87 | 0,34 | 0,20 | 0,51 |
| 6 | 0,67 | 0,14 | 0,059 | 0,26 |
| 8 | 0,54 | 0,048 | 0,013 | 0,13 |

A razão C/B fica entre 0,27 e 0,89 em todas as 12 combinações de n e L, sempre abaixo de 1. Com γ=0,02 fica entre 0,76 e 0,98.

**Controle em vetor de estado, L=n.** Entre 2 e 12 qubits a variância do HVA ideal cai 3,9 vezes (de 1,87 para 0,48) e a do ansatz genérico RY·RZ+CZ cai 113 vezes (de 0,103 para 9,1e-4).

**Regime profundo, n=6.**

| L | Primeira camada, B | Primeira camada, C | Última camada, B | Última camada, C | Última camada, C0 |
|---|---|---|---|---|---|
| 1 | 1,3 | 1,1 | 5,6e-1 | 4,2e-1 | 4,2e-1 |
| 2 | 6,8e-1 | 4,8e-1 | 4,4e-1 | 2,9e-1 | 3,8e-1 |
| 4 | 3,4e-1 | 1,7e-1 | 1,4e-1 | 7,6e-2 | 1,6e-1 |
| 8 | 5,4e-2 | 1,7e-2 | 3,8e-2 | 2,6e-2 | 8,9e-2 |
| 16 | 5,3e-3 | 6,2e-4 | 2,6e-3 | 1,4e-2 | 3,2e-2 |
| 32 | 7,3e-5 | 1,2e-6 | 4,0e-5 | 1,6e-2 | 1,9e-2 |
| 64 | 6,4e-9 | 1,3e-12 | 7,6e-9 | 1,9e-2 | 2,5e-2 |

**Início próximo da identidade** (ângulos com desvio 0,1), série L=n:

| n | A | B (p=0,05) | C (p=0,05, γ=0,1) |
|---|---|---|---|
| 4 | 1,51 | 0,69 | 0,33 |
| 6 | 1,90 | 0,61 | 0,19 |
| 8 | 2,18 | 0,54 | 0,12 |

Perto da identidade a variância é maior em todos os braços e quase não cai com n no braço B (0,69 para 0,54, contra 0,34 para 0,048 no início uniforme). No braço A ela cresce com n. A ordem entre os braços não muda: C continua abaixo de B.

**Custo em shots, n=8, L=4.** Para razão sinal-ruído 1 em uma componente do gradiente bastam 5 shots por circuito no braço A, 14 no B, 31 no C e 10 no C0. O gradiente completo pede 240 circuitos.

**Avaliação.**

- O braço A não mostra barren plateau, de acordo com o experimento G.
- O ruído unital produz a queda esperada com a profundidade: em `L=n`, a razão B/A vai de 0,40 (n=4) a 0,089 (n=8).
- Até 8 camadas, a bomba de Bell piora a variância do gradiente da primeira camada. A hipótese não se sustenta nesse regime.
- No regime profundo os braços se separam, e a comparação depende de qual parâmetro se olha. Em L=64, a variância do gradiente da última camada é 1,9e-2 no braço C contra 7,6e-9 no B, enquanto a da primeira camada é 1,3e-12 contra 6,4e-9. O cruzamento na última camada ocorre entre 8 e 16 camadas. A variância da própria perda segue o mesmo padrão (1,1e-3 contra 1,1e-9).
- O controle genérico decai muito mais depressa que o HVA, mas com 5 tamanhos o ajuste em lei de potência (expoente −2,9) descreve os dados melhor que o exponencial. Não é possível afirmar decaimento exponencial até 12 qubits com custo local e `L=n`.
- Nas séries em matriz densidade há 3 tamanhos. As inclinações estão na tabela do notebook, mas os dois modelos não são distinguíveis.
- Os números de shots são pequenos porque as variâncias ainda são de ordem 0,1 a 1. Eles valem para estes tamanhos e não extrapolam.

**Estado da arte.** O quadro observado no regime profundo é o que [Mele et al. (2024)](bibliografia/2024_Mele_2403.13927.pdf) prova: sob ruído não unital não há barren plateau para custos locais, porque só as últimas camadas, em número logarítmico, influenciam o valor esperado. [Singkanipa e Lidar (2024)](bibliografia/2024_Singkanipa_2402.08721.pdf) descreve o mesmo fenômeno como conjuntos-limite induzidos por ruído. O decaimento do braço B é o barren plateau induzido por ruído de [Wang et al. (2020)](bibliografia/2020_Wang_2007.14384.pdf). A ausência de platô no braço A segue de [Ragone et al. (2023)](bibliografia/2023_Ragone_2309.09342.pdf). [Grant et al. (2019)](bibliografia/2019_Grant_1903.05076.pdf) propõe inicialização em blocos de identidade para começar fora do platô. [Scriva et al. (2023)](bibliografia/2023_Scriva_2308.00044.pdf) estuda o custo em repetições sob ruído de shots justamente em cadeias de Ising. [Cerezo et al. (2023)](bibliografia/2023_Cerezo_2312.09121.pdf) lembra que escapar do platô por estrutura costuma implicar simulabilidade clássica, o que se aplica aos dois mecanismos vistos aqui.

**Próximo passo.** Medir a variância por camada, e não só na primeira e na última, para estimar a profundidade efetiva em função de γ.

## J. Otimização e ablação

**O que o script faz.** Treina os quatro braços com Adam (100 passos, taxa 0,05, L=4) em 10 sementes pareadas, para n=4 e 6 e h=0,5, 1 e 2. Avalia o critério piloto de C contra B e varre γ de 0 a 0,4.

**Resultado, medianas do gap por qubit.**

| n | h | A | B | C | C0 |
|---|---|---|---|---|---|
| 4 | 0,5 | 0,019 | 0,269 | 0,235 | 0,078 |
| 4 | 1 | 0,006 | 0,454 | 0,426 | 0,118 |
| 4 | 2 | 0,002 | 0,858 | 0,927 | 0,246 |
| 6 | 0,5 | 0,068 | 0,310 | 0,309 | 0,144 |
| 6 | 1 | 0,017 | 0,436 | 0,458 | 0,154 |
| 6 | 2 | 0,002 | 0,895 | 0,995 | 0,303 |

**Critério piloto, C menos B, pareado por semente.**

| n | h | Diferença média de gap | IC 95% | C vence em | Razão do gradiente inicial C/B |
|---|---|---|---|---|---|
| 4 | 0,5 | −0,021 | ±0,025 | 6/10 | 0,75 |
| 4 | 1 | +0,001 | ±0,029 | 4/10 | 0,76 |
| 4 | 2 | +0,061 | ±0,029 | 1/10 | 0,77 |
| 6 | 0,5 | +0,010 | ±0,006 | 1/10 | 0,69 |
| 6 | 1 | +0,026 | ±0,011 | 1/10 | 0,71 |
| 6 | 2 | +0,101 | ±0,020 | 0/10 | 0,74 |

O critério pede duas coisas: gradiente melhor que o de B e gap no máximo 0,02 pior. O gradiente inicial foi menor em todas as 6 configurações. O gap ficou dentro da tolerância em 3. A hipótese foi sustentada em 0 de 6.

**Ablação em γ (n=6, p=0,05).** O gap cresce com γ para h=1 (0,436 em γ=0 a 0,535 em γ=0,4) e para h=2 (0,895 a 1,256). Para h=0,5 fica plano (0,310 a 0,318).

**Avaliação.**

- A hipótese falsificável foi refutada neste regime, pelo critério definido antes da análise.
- O viés ferromagnético previsto na seção 7 aparece: o prejuízo cresce com o campo transversal e some na fase ferromagnética (h=0,5), onde o estado alvo da bomba se parece com o fundamental.
- Mesmo sem ruído, a bomba custa caro: o braço C0 termina de 0,06 a 0,30 acima do ideal.
- O ruído escolhido domina tudo. Os braços B e C terminam com pureza entre 0,22 e 0,55 e fidelidade abaixo de 0,66. A diferença entre C e B é pequena diante da distância de ambos ao ideal.
- No braço A com n=6 e h=0,5 a fidelidade é 0,74 com gap de 0,068. Nessa fase os dois estados mais baixos são quase degenerados e L=4 não basta.
- `⟨P⟩=1` em todos os treinos, como desenhado.

**Estado da arte.** [Sannia et al. (2023)](bibliografia/2023_Sannia_2310.15037.pdf) reporta ganho de treinabilidade com dissipação projetada em um exemplo sintético e em um de química quântica, com a dissipação construída e otimizada para o problema. O canal fixo testado aqui não tem essa propriedade, e o resultado negativo não contradiz aquele trabalho. Para o otimizador, [Stokes et al. (2019)](bibliografia/2019_Stokes_1909.02108.pdf) e [Kübler et al. (2019)](bibliografia/2019_Kubler_1909.09083.pdf) são as alternativas a testar. [Scriva et al. (2023)](bibliografia/2023_Scriva_2308.00044.pdf) e [Anschuetz e Kiani (2022)](bibliografia/2022_Anschuetz_2205.05786.pdf) dão o contexto de custo e de armadilhas. Contra o ruído em si, o caminho estabelecido é a mitigação de erros: extrapolação a ruído zero e cancelamento probabilístico em [Temme et al. (2016)](bibliografia/2016_Temme_1612.02058.pdf), a revisão [Cai et al. (2022)](bibliografia/2022_Cai_2210.00921.pdf) e o cancelamento com modelos de Pauli–Lindblad esparsos em [Berg et al. (2022)](bibliografia/2022_Berg_2201.09866.pdf).

**Próximo passo.** Três variações separam as explicações possíveis: ruído mais fraco (p de 0,005 a 0,01), γ treinável por camada e um canal cujo ponto fixo dependa de h.

## K. Ambiente e registro

**Resultado.** A execução completa levou 903 s (15 min) com RSS máximo de 0,45 GiB, em 16 núcleos. As células mais caras são I (495 s), F (236 s) e J (137 s). Foram gravadas 3.711 linhas de métricas em `resultados/resultados_piloto.parquet` e `.csv`, além das 61 checagens e da descrição do ambiente.

**Avaliação.** O piloto está muito abaixo do limite de memória de 8 GiB. O gargalo é a sobrecarga fixa de cerca de 25 ms por chamada ao PennyLane, que domina a célula F. O simulador próprio faz a mesma avaliação em menos de 1 ms para n=4.

**Estado da arte.** O PennyLane é descrito em [Bergholm et al. (2018)](bibliografia/2018_Bergholm_1811.04968.pdf), o Qiskit em [Javadi-Abhari et al. (2024)](bibliografia/2024_Javadi-Abhari_2405.08810.pdf) e o Mitiq, para mitigação de erros, em [LaRose et al. (2020)](bibliografia/2020_LaRose_2009.04417.pdf). A diferenciação adjunta usada nos simuladores é de [Jones e Gacon (2020)](bibliografia/2020_Jones_2009.02823.pdf).

## Conclusão sobre a hipótese central

A pergunta do notebook era se um canal dissipativo projetado preserva ou recupera gradientes úteis em relação a um baseline ruidoso sem piorar a energia final.

Para o canal de Bell fixo, com p=0,05 e γ=0,1, a resposta em 4 a 8 qubits e até 8 camadas é não. A bomba reduz o gradiente e não melhora a energia. Em circuitos profundos ela impede que o gradiente das últimas camadas desapareça, mas faz o circuito esquecer as primeiras. Isso concorda com a teoria de ruído não unital e não é uma recuperação de treinabilidade no sentido útil: a energia final não se beneficia.

O resultado não refuta a dissipação projetada em geral. Ele mostra que um canal fixo, escolhido sem olhar para o Hamiltoniano, não basta.

## Limitações

- Tamanhos pequenos: 3 valores de n em matriz densidade e 6 em vetor de estado. Nenhuma inclinação assintótica pode ser inferida.
- Um único nível de ruído principal (p=0,05) e um único canal dissipativo.
- 100 inicializações por configuração e 10 sementes por treino.
- O ansatz estudado é de férmions livres. As conclusões sobre o braço A não valem para ansätze com álgebra exponencial.
- Gradientes exatos de simulador nos treinos. O efeito de shots foi estimado, não simulado, no experimento J.
- Nada foi executado em hardware.

## Como reproduzir

```bash
make instalar   # Poetry, Python 3.12, todos os grupos de dependências
make infra      # confere versões, simuladores e credenciais
make piloto     # executa o laboratório no modo desta avaliação
```

`make smoke` roda uma versão reduzida em cerca de 1,5 min. As versões exatas estão em `poetry.lock`.
