for (const botao of document.querySelectorAll('[data-cadastro]')) {
    botao.addEventListener('click', () => window.menu.abrir(botao.dataset.cadastro));
}
document.getElementById('sair').addEventListener('click', () => window.auth.sair());

const btnBuscar = document.getElementById("btnBuscar")
const inputBuscar = document.getElementById("inputBuscar")
const listaBuscar = document.getElementById("lista")

btnBuscar.addEventListener('click', async () => {
    const pesquisa = await window.buscaApi.pesquisa(inputBuscar.value)
    console.log(pesquisa);
    listaBuscar.textContent = ''
    for (const resultado of pesquisa) {
        const trBusca = document.createElement('tr')
        const tdAluno = document.createElement('td')
        tdAluno.textContent = resultado.aluno
        const tdCurso = document.createElement('td')
        if (!resultado.curso) {
            tdCurso.textContent = "SEM CURSO"
        }else{
            tdCurso.textContent = resultado.curso
        }
        trBusca.appendChild(tdAluno)
        trBusca.appendChild(tdCurso)
        listaBuscar.appendChild(trBusca)
    }
})