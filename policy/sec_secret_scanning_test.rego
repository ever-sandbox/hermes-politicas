package hermes.testes.sec_secret_scanning

import data.hermes.checagens.sec_secret_scanning
import data.hermes.testes.fixtures as f

test_conforme if {
	count(sec_secret_scanning.achados) == 0 with input as f.estado([f.repo_ok]) with data.parametros as f.parametros
}

test_desligado if {
	count(sec_secret_scanning.achados) == 2 with input as f.estado([f.repo_com({"seguranca": object.union(f.repo_ok.seguranca, {"secret_scanning": false, "push_protection": false})})])
		with data.parametros as f.parametros
}

test_nulo_nao_verificavel if {
	some a in sec_secret_scanning.achados with input as f.estado([f.repo_com({"seguranca": object.union(f.repo_ok.seguranca, {"push_protection": null})})]) with data.parametros as f.parametros
	a.mensagem == "não foi possível verificar a opção push_protection (a coleta não trouxe a informação)"
}
