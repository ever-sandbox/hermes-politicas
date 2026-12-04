package hermes.testes.tok_ambiente_producao

import data.hermes.checagens.tok_ambiente_producao
import data.hermes.testes.fixtures as f

test_conforme if {
	count(tok_ambiente_producao.achados) == 0 with input as f.estado([f.repo_com({"environments": [f.prod_ok, {"nome": "dev", "revisores": 0}]})]) with data.parametros as f.parametros
}

test_producao_sem_revisor if {
	tok_ambiente_producao.achados == {{"alvo": "repo vendas-loja-api", "mensagem": "o environment de produção Production não exige aprovação de nenhum revisor"}} with input as f.estado([f.repo_com({"environments": [{"nome": "Production", "revisores": 0}]})])
		with data.parametros as f.parametros
}

test_nulo_nao_verificavel if {
	some a in tok_ambiente_producao.achados with input as f.estado([f.repo_com({"environments": [{"nome": "prod", "revisores": null}]})]) with data.parametros as f.parametros
	startswith(a.mensagem, "não foi possível verificar")
}

mensagens(envs, extra) := {m |
	some a in tok_ambiente_producao.achados with input as f.estado([f.repo_com({"environments": envs})])
		with data.parametros as object.union(f.parametros, extra)
	m := sprintf("%s|%s", [object.get(a, "status", "nao_conforme"), a.mensagem])
}

test_sem_ambiente_de_producao_fica_a_verificar if {
	every envs in [[], [{"nome": "dev", "revisores": 0}]] {
		ms := mensagens(envs, {})
		count(ms) == 1
		every m in ms { startswith(m, "a_verificar|nenhum environment de produção") }
	}
}

test_autoaprovacao_e_bypass_de_admin if {
	furado := object.union(f.prod_ok, {"impede_autoaprovacao": false, "admins_podem_pular": true})
	ms := mensagens([furado], {})
	count(ms) == 2
	every m in ms { startswith(m, "nao_conforme|") }
	count(mensagens([furado], {"producao_permite_autoaprovacao": true, "producao_permite_bypass_admin": true})) == 0
}

test_autoaprovacao_e_bypass_sem_dado if {
	ms := mensagens([{"nome": "prod", "revisores": 1}], {})
	count(ms) == 2
	every m in ms { startswith(m, "a_verificar|") }
}
