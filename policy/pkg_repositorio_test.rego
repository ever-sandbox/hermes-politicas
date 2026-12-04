package hermes.testes.pkg_repositorio

import data.hermes.checagens.pkg_repositorio
import data.hermes.testes.fixtures as f

test_conforme if {
	count(pkg_repositorio.achados) == 0 with input as f.estado([f.repo_ok]) with data.parametros as f.parametros
}

test_sem_repositorio if {
	pkg_repositorio.achados == {{"alvo": "pacote solto", "mensagem": "pacote (npm) sem repositório vinculado; ligue-o ao repositório que o publica"}} with input as object.union(f.estado([]), {"pacotes": [{"nome": "solto", "tipo": "npm", "visibilidade": "private", "repositorio": null}]})
		with data.parametros as f.parametros
}

test_nulo_nao_verificavel if {
	some a in pkg_repositorio.achados with input as object.union(f.estado([]), {"pacotes": null}) with data.parametros as f.parametros
	startswith(a.mensagem, "não foi possível verificar")
}

test_tipo_nao_lido_fica_a_verificar if {
	some a in pkg_repositorio.achados with input as object.union(f.estado([f.repo_ok]), {"coleta": {"pacotes_nao_lidos": ["npm"]}})
		with data.parametros as f.parametros
	a.status == "a_verificar"
	contains(a.mensagem, "npm")
}

test_estado_v1_fica_a_verificar if {
	some a in pkg_repositorio.achados with input as f.estado_v1([f.repo_ok]) with data.parametros as f.parametros
	a.status == "a_verificar"
}
