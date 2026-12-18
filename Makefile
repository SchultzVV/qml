# Atalhos do laboratório. Requer Poetry (https://python-poetry.org) e Python 3.12.
NB = Quantum_Machine_Learning_Laboratorio.ipynb
EXEC = poetry run jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.timeout=-1

.PHONY: instalar infra smoke piloto escala lab

instalar:  ## cria .venv/ e instala todos os grupos de dependências
	poetry install --with notebook,hardware

infra:     ## verifica ambiente, simuladores e credenciais
	$(EXEC) Infraestrutura.ipynb

smoke:     ## laboratório em modo reduzido (cerca de 1,5 min)
	QML_MODO=smoke $(EXEC) $(NB)

piloto:    ## laboratório no modo padrão (cerca de 15 min)
	QML_MODO=piloto $(EXEC) $(NB)

escala:    ## mais qubits, amostras e sementes
	QML_MODO=escala $(EXEC) $(NB)

lab:       ## abre o JupyterLab no ambiente do projeto
	poetry run jupyter lab
