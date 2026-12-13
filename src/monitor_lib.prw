// Monitor library - checagem HTTP/TCP e controle de estado

// CSS compartilhado pelas 3 paginas do dashboard web (status, /config,
// /analise) -- centralizado aqui (primeiro include de monitor.prw) pra
// nao duplicar estilo em cada gerador de HTML. Sem fonte/CDN externo de
// proposito: o dashboard roda numa rede interna (10.0.100.x) sem
// garantia de saida pra internet.
User Function MonCssBase()
Return ":root{--papel:#F2F3F0;--painel:#FFFFFF;--tinta:#1B2430;--suave:#5B6673;--regua:#D3D8DC;--link:#24527A;" + ;
    "--up:#1E7F4F;--up-bg:#E3F1E8;--down:#C62828;--down-bg:#FBE4E4;--warn:#A86400;--warn-bg:#F8EBD3;" + ;
    "--off:#6B7785;--off-bg:#E9ECEF;--sinal:Bahnschrift,'DIN Alternate','DIN Next','Roboto Condensed','Arial Narrow',sans-serif}" + ;
    "*{box-sizing:border-box}" + ;
    "body{margin:0;font:15px/1.5 system-ui,-apple-system,'Segoe UI',Roboto,Arial,sans-serif;background:var(--papel);color:var(--tinta)}" + ;
    "header.topbar{display:flex;align-items:baseline;justify-content:space-between;flex-wrap:wrap;gap:8px 24px;padding:18px 32px 12px;border-bottom:3px solid var(--tinta)}" + ;
    "header.topbar h1{margin:0;font:600 1.35rem/1.2 var(--sinal);letter-spacing:.01em}" + ;
    "header.topbar nav{display:flex;flex-wrap:wrap;gap:4px 20px}" + ;
    "header.topbar nav a{color:var(--suave);text-decoration:none;font-size:.92rem;padding:2px 0;border-bottom:2px solid transparent}" + ;
    "header.topbar nav a:hover{color:var(--tinta)}" + ;
    "header.topbar nav a[aria-current]{color:var(--tinta);border-bottom-color:var(--tinta)}" + ;
    "main{padding:24px 32px 48px;max-width:1180px}" + ;
    ".estado{margin:0 0 32px;padding:14px 18px;background:var(--painel);border-left:8px solid var(--up);font:600 1.6rem/1.2 var(--sinal)}" + ;
    ".estado small{display:block;margin-top:4px;font:400 .9rem/1.4 system-ui,sans-serif;color:var(--suave)}" + ;
    ".estado.alarme{background:var(--down);border-left-color:#7A1414;color:#fff;font-size:2rem}" + ;
    ".estado.alarme small{color:#FDE2E2}" + ;
    ".estado.espera{border-left-color:var(--off);font-size:1.15rem}" + ;
    ".meta{color:var(--suave);font-size:.85rem;margin:0 0 24px}" + ;
    ".card{margin:0 0 32px}" + ;
    ".card h2{margin:0 0 8px;padding-bottom:6px;border-bottom:1px solid var(--regua);font:600 1.05rem/1.3 var(--sinal)}" + ;
    "table{width:100%;border-collapse:collapse;font-size:.92rem;background:var(--painel)}" + ;
    "th{text-align:left;padding:8px 12px;color:var(--suave);font-weight:600;font-size:.82rem;border-bottom:1px solid var(--regua);white-space:nowrap}" + ;
    "td{padding:9px 12px;border-bottom:1px solid var(--regua);vertical-align:middle}" + ;
    "th.num,td.num{text-align:right;font-variant-numeric:tabular-nums}" + ;
    "td.unidade{font:600 1rem var(--sinal);letter-spacing:.02em}" + ;
    "tr.cai td.unidade{box-shadow:inset 6px 0 0 var(--down);color:var(--down)}" + ;
    "tr.quar td.unidade{box-shadow:inset 6px 0 0 var(--warn)}" + ;
    "details{border-bottom:1px solid var(--regua)}" + ;
    "summary{cursor:pointer;padding:8px 4px;color:var(--suave)}" + ;
    "summary b{display:inline-block;min-width:5.5em;color:var(--tinta);font:600 1rem var(--sinal);letter-spacing:.02em}" + ;
    "details[open] summary{color:var(--tinta)}" + ;
    "details table{margin:0 0 14px}" + ;
    "a.carga{display:inline-block;padding:2px}" + ;
    ".servers{display:inline-flex;align-items:flex-end;gap:3px;height:26px;vertical-align:middle}" + ;
    ".servers i{display:block;width:9px;min-height:3px;background:var(--up)}" + ;
    ".servers i.quarentena{background:var(--warn)}" + ;
    ".servers i.desabilitado{background:var(--off)}" + ;
    ".servers i.down{background:var(--down)}" + ;
    ".badge{display:inline-block;padding:1px 8px;border-radius:3px;font:600 .78rem/1.6 var(--sinal);letter-spacing:.04em;white-space:nowrap}" + ;
    ".badge-up,.badge-ok{background:var(--up-bg);color:var(--up)}" + ;
    ".badge-down{background:var(--down-bg);color:var(--down)}" + ;
    ".badge-quarentena{background:var(--warn-bg);color:var(--warn)}" + ;
    ".badge-desabilitado,.badge-off{background:var(--off-bg);color:var(--off)}" + ;
    ".msg{padding:12px 16px;margin-bottom:20px;background:var(--warn-bg);border-left:6px solid var(--warn)}" + ;
    ".empty{color:var(--suave)}" + ;
    "a{color:var(--link)}" + ;
    "code{background:var(--off-bg);padding:1px 6px;font-size:.85em}" + ;
    "textarea{width:100%;min-height:280px;font:13px/1.5 ui-monospace,Consolas,monospace;padding:10px;border:1px solid var(--regua);background:var(--painel)}" + ;
    "input[type=password]{padding:8px 10px;border:1px solid var(--regua);font:inherit}" + ;
    "button{padding:8px 18px;border:none;background:var(--tinta);color:#fff;font:600 .95rem var(--sinal);cursor:pointer}" + ;
    "button:disabled{background:var(--off);cursor:not-allowed}" + ;
    "a:focus-visible,summary:focus-visible,button:focus-visible,input:focus-visible,textarea:focus-visible{outline:3px solid var(--link);outline-offset:2px}" + ;
    "section.card{overflow-x:auto}" + ;
    "@media(max-width:760px){header.topbar,main{padding-left:14px;padding-right:14px}.estado{font-size:1.3rem}.estado.alarme{font-size:1.5rem}.col-opc{display:none}td,th{padding:8px 6px}}"

// Badge de status -- usado nas 3 paginas pra UP/DOWN/OK/QUARENTENA/
// DESABILITADO em vez de pintar a linha inteira da tabela.
User Function MonBadge(cStatus)
    Local cClasse := "badge-off"

    If cStatus == "UP" .Or. cStatus == "OK"
        cClasse := IIF(cStatus == "UP", "badge-up", "badge-ok")
    ElseIf cStatus == "DOWN"
        cClasse := "badge-down"
    ElseIf cStatus == "QUARENTENA"
        cClasse := "badge-quarentena"
    ElseIf cStatus == "DESABILITADO"
        cClasse := "badge-desabilitado"
    EndIf
Return "<span class='badge " + cClasse + "'>" + cStatus + "</span>"

User Function MonLoadState(cStatePath)
    Local oState := JsonObject():New()
    Local cTxt   := MemoRead(cStatePath)

    If cTxt != ""
        If ValType(oState:FromJson(cTxt)) == "C"
            ConOut("AVISO: state.json corrompido, ignorando e comecando do zero")
            oState := JsonObject():New()
        EndIf
    EndIf
Return oState

User Function MonGetStatusAnterior(oState, cUnidade)
    If !oState:HasProperty(cUnidade)
        Return "DESCONHECIDO"
    EndIf
Return oState[cUnidade]

User Function MonSetStatus(oState, cUnidade, cStatus, nLatenciaMs)
    oState[cUnidade] := cStatus
    oState[cUnidade + "_LATENCIA"] := nLatenciaMs
Return Nil

User Function MonGetLatenciaAnterior(oState, cChave)
    If !oState:HasProperty(cChave + "_LATENCIA")
        Return -1
    EndIf
Return oState[cChave + "_LATENCIA"]

User Function MonSaveState(cStatePath, oState)
Return MemoWrite(cStatePath, oState:ToJson())

// Log com teto: passando de MON_LOG_MAX bytes, o atual vira <log>.1 (substitui o
// anterior) e recomeca vazio -- no maximo ~2x o teto em disco, em vez de crescer
// para sempre num servico que roda meses.
#define MON_LOG_MAX 5242880

User Function MonLog(cLogPath, cTexto)
    Local cLinha := DTOC(Date()) + " " + Time() + " - " + cTexto + Chr(13) + Chr(10)
    Local nH := FOpen(cLogPath, 1)

    If nH >= 0 .And. FSeek(nH, 0, 2) >= MON_LOG_MAX
        FClose(nH)
        FErase(cLogPath + ".1")
        FRename(cLogPath, cLogPath + ".1")
        nH := -1
    EndIf
    If nH < 0
        nH := FCreate(cLogPath)
    EndIf
    If nH >= 0
        FSeek(nH, 0, 2)
        FWrite(nH, cLinha)
        FClose(nH)
    EndIf
Return Nil

// Ultimos nBytes de um arquivo (texto inteiro se for menor), sem carregar o
// resto na memoria -- o log de meses passa de centenas de MB.
User Function MonFimArquivo(cPath, nBytes)
    Local nH := FOpen(cPath, 0)
    Local nTam
    Local cTxt := ""

    If nH < 0
        Return ""
    EndIf
    nTam := FSeek(nH, 0, 2)
    FSeek(nH, Max(0, nTam - nBytes), 0)
    cTxt := FReadStr(nH, Min(nTam, nBytes))
    FClose(nH)
Return cTxt

// Tamanho do arquivo em bytes (-1 se nao abrir), sem ler o conteudo.
User Function MonTamArquivo(cPath)
    Local nH := FOpen(cPath, 0)
    Local nTam

    If nH < 0
        Return -1
    EndIf
    nTam := FSeek(nH, 0, 2)
    FClose(nH)
Return nTam

// Cabecalho comum das tres paginas: titulo e navegacao, com a pagina atual
// marcada (aria-current) em vez de um link "voltar".
User Function MonTopo(cTitulo, cAtual)
    Local aLinks := {{"/", "Unidades"}, {"/analise", "An&aacute;lise hist&oacute;rica"}, {"/config", "Configurar unidades"}}
    Local cNav := ""
    Local i

    For i := 1 To Len(aLinks)
        cNav += "<a href='" + aLinks[i][1] + "'"
        If aLinks[i][1] == cAtual
            cNav += " aria-current='page'"
        EndIf
        cNav += ">" + aLinks[i][2] + "</a>"
    Next
Return "<header class='topbar'><h1>" + cTitulo + "</h1><nav>" + cNav + "</nav></header>"

// Memoria do broker (KB) em GB com uma casa: 6290192 -> "6,0 GB".
User Function MonGB(nKb)
Return StrTran(AllTrim(Str(nKb / 1048576, 12, 1)), ".", ",") + " GB"

User Function MonLoadConfig(cConfigPath)
    Local oConfig := JsonObject():New()
    Local cTxt := MemoRead(cConfigPath)

    If cTxt == ""
        Return Nil
    EndIf
    If ValType(oConfig:FromJson(cTxt)) == "C"
        Return Nil
    EndIf
Return oConfig

User Function MonGetUnidades(oConfig)
    If !oConfig:HasProperty("unidades")
        Return {}
    EndIf
    If ValType(oConfig["unidades"]) != "A"
        Return {}
    EndIf
Return oConfig["unidades"]

// Gate reusado no startup (fatal se invalido) e no hot-reload de cada
// ciclo do MonitorMain (se invalido, mantem o config anterior em memoria
// em vez de derrubar o loop) -- necessario desde que o dashboard web
// ganhou a capacidade de editar config.json em producao.
User Function MonConfigValido(oConfig)
    If oConfig == Nil
        Return .F.
    EndIf
    If Len(MonGetUnidades(oConfig)) == 0
        Return .F.
    EndIf
    If !oConfig:HasProperty("intervaloSegundos") .Or. oConfig["intervaloSegundos"] <= 0
        Return .F.
    EndIf
    If !oConfig:HasProperty("timeoutMs") .Or. oConfig["timeoutMs"] <= 0
        Return .F.
    EndIf
Return .T.

User Function MonMontarMensagem(cUnidade, cHost, nPort, cStatusNovo)
    Local cTexto

    If cStatusNovo == "DOWN"
        cTexto := "[ALERTA] " + cUnidade + " (" + cHost + ":" + AllTrim(Str(nPort)) + ") caiu"
    Else
        cTexto := "[OK] " + cUnidade + " (" + cHost + ":" + AllTrim(Str(nPort)) + ") voltou"
    EndIf
Return cTexto

User Function MonNotificarTelegram(cToken, cChatId, cTexto)
    Local cUrl    := "https://api.telegram.org/bot" + cToken + "/sendMessage"
    Local oBody   := JsonObject():New()
    Local nStatus

    oBody["chat_id"] := cChatId
    oBody["text"]    := cTexto

    nStatus := FWHttpPost(cUrl, oBody:ToJson(), "application/json")
Return (nStatus >= 200 .And. nStatus < 300)

User Function MonPingServico(cChave, cHost, nPort, nTimeoutMs)
    Local oRes := JsonObject():New()
    Local nT1

    oRes["UNIDADE"] := cChave
    oRes["HOST"]    := cHost
    oRes["PORT"]    := nPort

    nT1 := TimeCounter()
    oRes["UP"]         := PING(cHost, nPort, nTimeoutMs)
    oRes["LATENCIAMS"] := TimeCounter() - nT1
    oRes["ERRO"]       := ""
Return oRes

User Function MonProcessarResultado(cChave, cRotulo, oRes, oState, cLogPath, cToken, cChatId)
    Local cStatusAnterior
    Local cStatusNovo
    Local nLatenciaMs
    Local cMsg

    cStatusAnterior := MonGetStatusAnterior(oState, cChave)
    cStatusNovo := IIF(oRes["UP"], "UP", "DOWN")
    nLatenciaMs := Round(oRes["LATENCIAMS"], 0)

    MonLog(cLogPath, cChave + " " + oRes["HOST"] + ":" + AllTrim(Str(oRes["PORT"])) + " status=" + cStatusNovo + " latenciaMs=" + AllTrim(Str(nLatenciaMs)))

    If cStatusNovo != cStatusAnterior
        If cStatusAnterior != "DESCONHECIDO" .Or. cStatusNovo == "DOWN"
            cMsg := MonMontarMensagem(cRotulo, oRes["HOST"], oRes["PORT"], cStatusNovo)
            If MonNotificarTelegram(cToken, cChatId, cMsg)
                MonLog(cLogPath, cChave + " notificou telegram com sucesso")
            Else
                MonLog(cLogPath, cChave + " falha ao notificar telegram (http=" + AllTrim(Str(FWHttpStatus())) + " erro=" + FWHttpError() + ")")
            EndIf
        EndIf
    EndIf

    MonSetStatus(oState, cChave, cStatusNovo, nLatenciaMs)
Return Nil

User Function MonProcessarDbaccess(cUnidade, cHostAppserver, nPortaDbaccess, nTimeoutMs, oState, cLogPath, cToken, cChatId)
    Local cChave := cUnidade + "_DBACCESS"
    Local oRes
    Local e

    Try
        oRes := MonPingServico(cChave, cHostAppserver, nPortaDbaccess, nTimeoutMs)
        MonProcessarResultado(cChave, cUnidade + " dbaccess", oRes, oState, cLogPath, cToken, cChatId)
    Catch e
        MonLog(cLogPath, cChave + " erro_interno=" + e:description)
    EndTry
Return oRes

User Function MonProcessarLicenseServer(cHost, nPort, nTimeoutMs, oState, cLogPath, cToken, cChatId)
    Local cChave := "LICENSE_SERVER"
    Local oRes
    Local e

    Try
        oRes := MonPingServico(cChave, cHost, nPort, nTimeoutMs)
        MonProcessarResultado(cChave, "License Server", oRes, oState, cLogPath, cToken, cChatId)
    Catch e
        MonLog(cLogPath, cChave + " erro_interno=" + e:description)
    EndTry
Return oRes
