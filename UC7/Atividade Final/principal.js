for (const botao of document.querySelectorAll('[data-cadastro]')) {
    botao.addEventListener('click', () => window.menu.abrir(botao.dataset.cadastro));
}
document.getElementById('sair').addEventListener('click', () => window.auth.sair());

const btnBuscar = document.getElementById("btnBuscar")
const inputBuscar = document.getElementById("inputBuscar")
const listaBuscar = document.getElementById("lista")
const colunaUm = document.getElementById("colunaUm")
const colunaDois = document.getElementById("colunaDois")
const colunaTres = document.getElementById("colunaTres")


btnBuscar.addEventListener('click', async (event) => {
    const selecionado = document.querySelector('input[name="alunoOuCurso"]:checked')
    event.preventDefault()
    const pesquisa = await window.buscaApi.pesquisa(inputBuscar.value, Boolean(selecionado.value))
    listaBuscar.textContent = ""
    if (Boolean(selecionado.value)) {
        colunaUm.textContent = "Nome aluno"
        colunaDois.textContent = "Nome curso"
        colunaTres.textContent = "Data de matricula"
        for (const resultado of pesquisa) {
            console.log(resultado);
            const trBusca = document.createElement('tr')
            const tdAluno = document.createElement('td')
            tdAluno.textContent = resultado.aluno
            const tdCurso = document.createElement('td')
            if (!resultado.curso) {
                tdCurso.textContent = "SEM CURSO"
            } else {
                tdCurso.textContent = resultado.curso
            }
            const tdData = document.createElement('td')
            if (!resultado.data_matricula) {
                tdData.textContent = "SEM CURSO"
            } else {
                let data = new Date(resultado.data_matricula)
                tdData.textContent = `${data.getDay()}/${data.getMonth()}/${data.getFullYear()}`
            }
            trBusca.appendChild(tdAluno)
            trBusca.appendChild(tdCurso)
            trBusca.appendChild(tdData)
            listaBuscar.appendChild(trBusca)
        }
    } else {
        colunaUm.textContent = "Nome curso"
        colunaDois.textContent = "Descrição"
        colunaTres.textContent = "matriculados"
        for (const resultado of pesquisa) {
            console.log(resultado);
            const trBusca = document.createElement('tr')
            const tdAluno = document.createElement('td')
            tdAluno.textContent = resultado.nome
            const tdCurso = document.createElement('td')
            tdCurso.textContent = resultado.descricao
            const tdQuantidade = document.createElement('td')
            tdQuantidade.textContent = resultado.total_alunos
            trBusca.appendChild(tdAluno)
            trBusca.appendChild(tdCurso)
            trBusca.appendChild(tdQuantidade)
            listaBuscar.appendChild(trBusca)
        }
    }
})