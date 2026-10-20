(() => {
	'use strict';
	const form = document.getElementById('fornecedorCadastro');
	if (!form) return;
	const modalElement = document.getElementById('cadastroModal');
	const modal = new bootstrap.Modal(modalElement);
	const mensagem = document.getElementById('cadastroModalMensagem');
	const spinner = document.getElementById('cadastroSpinner');
	const fechar = document.getElementById('cadastroModalFechar');
	const enviar = form.querySelector('[type="submit"]');
	let ocupado = false;
	let sucesso = false;
	modalElement.addEventListener('shown.bs.modal', () => { if (!fechar.disabled) fechar.focus(); });
	modalElement.addEventListener('hidden.bs.modal', () => {
		if (sucesso) form.elements.nmFornecedor.focus();
		else enviar.focus();
	});
	const concluir = (ok, texto) => {
		ocupado = false;
		sucesso = ok;
		form.removeAttribute('aria-busy');
		enviar.disabled = false;
		spinner.classList.add('d-none');
		mensagem.textContent = texto;
		mensagem.className = ok ? 'mb-0 text-success' : 'mb-0 text-danger';
		fechar.disabled = false;
		fechar.textContent = ok ? 'Concluir' : 'Voltar ao formulário';
		if (ok) {
			form.reset();
		}
		if (modalElement.classList.contains('show')) fechar.focus();
	};
	form.addEventListener('submit', async (event) => {
		event.preventDefault();
		if (ocupado || !form.reportValidity()) return;
		ocupado = true;
		sucesso = false;
		// Captura antes de bloquear o botão e mantém todos os valores do multiselect.
		const dados = new URLSearchParams(new FormData(form));
		enviar.disabled = true;
		form.setAttribute('aria-busy', 'true');
		spinner.classList.remove('d-none');
		fechar.disabled = true;
		mensagem.className = 'mb-0';
		mensagem.textContent = 'Enviando cadastro. Aguarde a conclusão.';
		modal.show();
		let token;
		try {
			if (typeof window.cmsAuth?.accessToken !== 'function') {
				concluir(false, 'A página está desatualizada. Recarregue antes de enviar. Seus dados foram preservados.');
				return;
			}
			token = await window.cmsAuth.accessToken();
			if (typeof token !== 'string' || !token.trim()) {
				const erro = new Error('Token indisponível.');
				erro.status = 401;
				throw erro;
			}
		} catch (erro) {
			concluir(false, erro.status === 401
				? 'Sua sessão expirou. Entre novamente antes de reenviar. Seus dados foram preservados.'
				: 'Não foi possível renovar seu acesso. Verifique sua conexão e tente novamente. Seus dados foram preservados.');
			return;
		}
		try {
			const xhr = new XMLHttpRequest();
			xhr.open('POST', form.action);
			xhr.timeout = 30000;
			xhr.setRequestHeader('Authorization', `Bearer ${token}`);
			xhr.setRequestHeader('X-Requested-With', 'XMLHttpRequest');
			xhr.setRequestHeader('Accept', 'application/json');
			xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded;charset=UTF-8');
			xhr.onload = () => {
				let resposta;
				try { resposta = JSON.parse(xhr.responseText); } catch (_) { /* Tratada abaixo. */ }
				const ok = xhr.status === 201 && resposta?.error === false;
				const texto = xhr.status === 401 ? 'Sua sessão expirou. Entre novamente antes de reenviar.'
					: (ok || xhr.status === 422) && typeof resposta?.message === 'string' ? resposta.message
						: 'Não foi possível confirmar o cadastro. Consulte a lista antes de tentar novamente.';
				concluir(ok, texto);
			};
			const falhaConexao = () => concluir(false, 'Conexão interrompida ou tempo esgotado. Consulte a lista antes de reenviar para evitar duplicidade.');
			xhr.onerror = falhaConexao;
			xhr.ontimeout = falhaConexao;
			xhr.onabort = falhaConexao;
			xhr.send(dados.toString());
		} catch (_) {
			concluir(false, 'Não foi possível iniciar o envio. Tente novamente. Seus dados foram preservados.');
		}
	});
})();
