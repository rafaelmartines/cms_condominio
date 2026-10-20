<cfoutput>
<div class="fornecedor-cadastro mx-auto">
	<a class="cadastro-voltar d-inline-flex align-items-center gap-2 mb-3 mb-sm-4" href="/fornecedores"><i class="bi bi-arrow-left" aria-hidden="true"></i>Fornecedores</a>
	<header class="d-flex flex-column flex-sm-row align-items-start gap-3 mb-4">
		<span class="cadastro-icone rounded-3 d-inline-flex align-items-center justify-content-center flex-shrink-0"><i class="bi bi-person-plus fs-4" aria-hidden="true"></i></span>
		<div>
			<h1 class="h3 fw-semibold mb-2">Cadastrar fornecedor</h1>
			<p class="text-body-secondary mb-0">Adicione um profissional ou uma empresa à lista do condomínio.</p>
		</div>
	</header>
	<cfif len( prc.mensagem )><div class="alert alert-success" role="status">#encodeForHTML( prc.mensagem )#</div></cfif>
	<cfif len( prc.erro )><div class="alert alert-danger" role="alert">#encodeForHTML( prc.erro )#</div></cfif>
	<form id="fornecedorCadastro" method="post" action="/fornecedores/adicionar" class="card shadow-sm rounded-4">
		<div class="cadastro-conteudo">
			<section aria-labelledby="cadastroDadosTitulo" class="mb-4">
				<div class="d-flex flex-wrap align-items-baseline justify-content-between gap-2 mb-3">
					<h2 id="cadastroDadosTitulo" class="h6 fw-semibold mb-0">Dados principais</h2>
					<span class="small text-body-secondary">* Campos obrigatórios</span>
				</div>
				<div class="row g-3 g-lg-4">
					<div class="col-12 col-lg-7">
						<label for="nmFornecedor" class="form-label fw-semibold">Nome do fornecedor *</label>
						<input id="nmFornecedor" name="nmFornecedor" type="text" class="form-control" required maxlength="100" autocomplete="name" placeholder="Nome do profissional ou negócio" value="#encodeForHTMLAttribute( prc.dados.nmFornecedor )#">
					</div>
					<div class="col-12 col-lg-5">
						<label for="nrTelefone" class="form-label fw-semibold">WhatsApp *</label>
						<input id="nrTelefone" name="nrTelefone" type="tel" inputmode="tel" autocomplete="tel" class="form-control" required maxlength="25" aria-describedby="telefoneAjuda" placeholder="55 11 99999-9999" value="#encodeForHTMLAttribute( prc.dados.nrTelefone )#">
						<div id="telefoneAjuda" class="form-text">Inclua o código do país e o DDD.</div>
					</div>
				</div>
			</section>
			<section class="cadastro-servicos border-top pt-4 mb-4" aria-labelledby="categoriasLabel">
				<label id="categoriasLabel" for="categorias" class="form-label fw-semibold">Serviços / categorias *</label>
				<select id="categorias" name="categorias" class="form-select" multiple required size="6" aria-describedby="categoriasAjuda">
					<cfloop array="#prc.categorias#" index="categoria">
						<option value="#encodeForHTMLAttribute( categoria.cdCategoria )#" <cfif arrayFind( prc.dados.categorias, categoria.cdCategoria )>selected</cfif>>#encodeForHTML( categoria.txCategoria )#</option>
					</cfloop>
				</select>
				<div id="categoriasAjuda" class="form-text">Selecione uma ou mais categorias. No computador, mantenha Ctrl (Windows/Linux) ou Command (Mac) pressionado para selecionar várias opções.</div>
				<cfif NOT arrayLen( prc.categorias )><p class="text-body-secondary mt-2 mb-0">Nenhuma categoria ativa. Solicite o cadastro de uma categoria antes de continuar.</p></cfif>
			</section>
			<details class="cadastro-opcionais border rounded-3" <cfif len( prc.dados.nmEmpresa ) OR len( prc.dados.txInstagram )>open</cfif>>
				<summary class="p-3 fw-semibold">Informações complementares <span class="fw-normal text-body-secondary small">(opcional)</span></summary>
				<div class="row g-3 px-3 pb-3 pt-2">
					<div class="col-12 col-lg-6">
						<label for="nmEmpresa" class="form-label">Empresa</label>
						<input id="nmEmpresa" name="nmEmpresa" type="text" autocomplete="organization" class="form-control" maxlength="150" placeholder="Nome da empresa" value="#encodeForHTMLAttribute( prc.dados.nmEmpresa )#">
					</div>
					<div class="col-12 col-lg-6">
						<label for="txInstagram" class="form-label">Instagram</label>
						<input id="txInstagram" name="txInstagram" type="text" autocapitalize="none" spellcheck="false" class="form-control" maxlength="31" aria-describedby="instagramAjuda" placeholder="@usuario" value="#encodeForHTMLAttribute( prc.dados.txInstagram )#">
						<div id="instagramAjuda" class="form-text">Somente o nome de usuário, sem o link.</div>
					</div>
				</div>
			</details>
		</div>
		<div class="cadastro-acoes d-flex flex-column flex-sm-row align-items-stretch align-items-sm-center justify-content-sm-end gap-3 border-top">
			<button class="btn btn-primary px-4" type="submit" <cfif NOT arrayLen( prc.categorias )>disabled</cfif>><i class="bi bi-check2 me-2" aria-hidden="true"></i>Cadastrar fornecedor</button>
			<a class="btn btn-outline-secondary" href="/fornecedores">Cancelar</a>
		</div>
	</form>
</div>
<div class="modal" id="cadastroModal" tabindex="-1" aria-labelledby="cadastroModalTitulo" aria-describedby="cadastroModalMensagem" aria-hidden="true" data-bs-backdrop="static" data-bs-keyboard="false">
	<div class="modal-dialog modal-dialog-centered modal-dialog-scrollable">
		<div class="modal-content">
			<div class="modal-header"><h2 class="modal-title fs-5" id="cadastroModalTitulo">Cadastro de fornecedor</h2></div>
			<div class="modal-body" role="status" aria-live="polite" aria-atomic="true">
				<div id="cadastroSpinner" class="spinner-border text-primary mb-3" aria-hidden="true"></div>
				<p id="cadastroModalMensagem" class="mb-0"></p>
			</div>
			<div class="modal-footer"><button id="cadastroModalFechar" type="button" class="btn btn-primary" data-bs-dismiss="modal" disabled>Fechar</button></div>
		</div>
	</div>
</div>
</cfoutput>

<cfsavecontent variable="prc.styles">
	<link rel="stylesheet" href="/includes/css/fornecedor-cadastro.css?v=20261019-2">
</cfsavecontent>
<cfsavecontent variable="prc.scripts">
	<script src="/includes/js/fornecedor-cadastro.js?v=20261019-2"></script>
</cfsavecontent>
