package hermes.testes.lcy_archive

import data.hermes.checagens.lcy_archive
import data.hermes.testes.fixtures as f

camada_archive := object.union(f.parametros, {"camada": "archive"})

test_conforme if {
	count(lcy_archive.achados) == 0 with input as f.estado([f.repo_com({"arquivado": true})]) with data.parametros as camada_archive
}

test_fora_da_camada_archive_nao_se_aplica if {
	count(lcy_archive.achados) == 0 with input as f.estado([f.repo_ok]) with data.parametros as f.parametros
}

test_nao_arquivado_e_interno if {
	msgs := {a.mensagem | some a in lcy_archive.achados} with input as f.estado([f.repo_com({"visibilidade": "internal"})])
		with data.parametros as camada_archive
	msgs == {
		"repositório não está arquivado; na org de arquivo todos devem estar",
		"repositório está internal; na org de arquivo deve ser private",
	}
}

test_nulo_nao_verificavel if {
	some a in lcy_archive.achados with input as f.estado([f.repo_com({"arquivado": null})]) with data.parametros as camada_archive
	startswith(a.mensagem, "não foi possível verificar")
}

test_nao_aplicavel_fora_da_camada if {
	contains(lcy_archive.nao_aplicavel, "camada archive") with input as f.estado([f.repo_ok]) with data.parametros as f.parametros
	not lcy_archive.nao_aplicavel with input as f.estado([f.repo_ok]) with data.parametros as camada_archive
}
