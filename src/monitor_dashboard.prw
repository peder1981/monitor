#include "monitor_lib.prw"

// Dashboard web consolidado -- servido pelo proprio MonitorService via
// WSRestServer (nativa disponivel a partir do ADVPP v4.2.0, que devolve
// HTML cru via Return {"__RAW_HTTP__", cContentType, cBody}). A rota HTTP
// roda numa VM isolada (sem acesso as variaveis do loop principal), entao
// le sempre o snapshot mais recente gravado em disco por
// MonSalvarDashboard -- mesmo padrao ja usado por state.json.

// JsonObject:ToJson() do AdvPP nao serializa array/objeto aninhado (so
// faz stringify raso de qualquer valor que nao seja string/numero/bool/
// nil) -- entao dashboard.json (que tem UNIDADES como array de objetos,
// cada um com um array SERVERS aninhado) e montado aqui na mao, string
// por string. FromJson() (leitura, em MonRotaDashboard) recursa
// corretamente de verdade, entao o round-trip funciona.
User Function MonJsonEscape(cTexto)
    cTexto := StrTran(cTexto, "\", "\\")
    cTexto := StrTran(cTexto, '"', '\"')
Return cTexto

User Function MonBoolJson(lVal)
Return IIF(lVal, "true", "false")

User Function MonServersParaJson(aServers)
    Local cJson := "["
    Local i
    Local oS

    For i := 1 To Len(aServers)
        oS := aServers[i]
        If i > 1
            cJson += ","
        EndIf
        cJson += '{"HOSTPORTA":"' + MonJsonEscape(oS["HOSTPORTA"]) + '",'
        cJson += '"STATUS":"' + MonJsonEscape(oS["STATUS"]) + '",'
        cJson += '"USUARIOS":' + AllTrim(Str(oS["USUARIOS"])) + ','
        cJson += '"MEMORIAKB":' + AllTrim(Str(oS["MEMORIAKB"])) + ','
        cJson += '"CPU":' + AllTrim(Str(oS["CPU"])) + '}'
    Next
    cJson += "]"
Return cJson

User Function MonUnidadesParaJson(aUnidades)
    Local cJson := "["
    Local i
    Local oU

    For i := 1 To Len(aUnidades)
        oU := aUnidades[i]
        If i > 1
            cJson += ","
        EndIf
        cJson += '{"UNIDADE":"' + MonJsonEscape(oU["UNIDADE"]) + '",'
        cJson += '"HOST":"' + MonJsonEscape(oU["HOST"]) + '",'
        cJson += '"PORT":' + AllTrim(Str(oU["PORT"])) + ','
        cJson += '"UP":' + MonBoolJson(oU["UP"]) + ','
        cJson += '"LATENCIAMS":' + AllTrim(Str(oU["LATENCIAMS"])) + ','
        cJson += '"SESSOESATIVAS":' + AllTrim(Str(oU["SESSOESATIVAS"])) + ','
        cJson += '"CONEXOESATIVAS":' + AllTrim(Str(oU["CONEXOESATIVAS"])) + ','
        cJson += '"ENDPOINT":"' + MonJsonEscape(IIF(oU:HasProperty("ENDPOINT"), oU["ENDPOINT"], "/totvs_broker_query")) + '",'
        cJson += '"SERVERS":' + MonServersParaJson(oU["SERVERS"]) + '}'
    Next
    cJson += "]"
Return cJson

User Function MonChecagemParaJson(oChk)
    Local cJson

    If oChk == Nil
        Return "null"
    EndIf

    cJson := '{"UNIDADE":"' + MonJsonEscape(oChk["UNIDADE"]) + '",'
    cJson += '"HOST":"' + MonJsonEscape(oChk["HOST"]) + '",'
    cJson += '"PORT":' + AllTrim(Str(oChk["PORT"])) + ','
    cJson += '"UP":' + MonBoolJson(oChk["UP"]) + ','
    cJson += '"LATENCIAMS":' + AllTrim(Str(oChk["LATENCIAMS"]))
    cJson += '}'
Return cJson

User Function MonChecagensParaJson(aChks)
    Local cJson := "["
    Local i

    For i := 1 To Len(aChks)
        If i > 1
            cJson += ","
        EndIf
        cJson += MonChecagemParaJson(aChks[i])
    Next
    cJson += "]"
Return cJson

// nIntervaloSegundos e opcional (chamada antiga de 4 args continua
// funcionando, cai no default abaixo) -- usado so pra montar o
// <meta http-equiv='refresh'> do dashboard (achado importante da
// revisao final: a pagina nao se recarregava sozinha, e o README
// afirmava que sim). Default de 30s evita "content='0'" (recarregaria
// em loop) quando o valor vier ausente/invalido.
User Function MonSalvarDashboard(cPath, aUnidadesRes, aDbaccessRes, oLicenseRes, nIntervaloSegundos)
    Local cJson := "{"
    Local nIntervalo := IIF(nIntervaloSegundos == Nil .Or. nIntervaloSegundos <= 0, 30, nIntervaloSegundos)

    cJson += '"ATUALIZADOEM":"' + MonJsonEscape(DTOC(Date()) + " " + Time()) + '",'
    cJson += '"INTERVALOSEGUNDOS":' + AllTrim(Str(nIntervalo)) + ','
    cJson += '"UNIDADES":' + MonUnidadesParaJson(aUnidadesRes) + ','
    cJson += '"DBACCESS":' + MonChecagensParaJson(aDbaccessRes) + ','
    cJson += '"LICENSESERVER":' + MonChecagemParaJson(oLicenseRes)
    cJson += "}"
Return MemoWrite(cPath, cJson)

// Achado do operador em campo: quer clicar no host:porta do dashboard e
// abrir a pagina de verdade do broker no navegador, pra olhar detalhe
// sem precisar digitar a URL na mao. Usa o ENDPOINT configurado da
// propria unidade (inclusive o customizado das bases em build antiga,
// ver monitor_broker.prw:MonMontarUrlBroker) -- link tem que bater com
// o que o monitor realmente checa, nao um caminho fixo.
User Function MonUrlPaginaBroker(oU)
    Local cEndpoint := IIF(oU:HasProperty("ENDPOINT") .And. oU["ENDPOINT"] != "", oU["ENDPOINT"], "/totvs_broker_query")
Return "http://" + oU["HOST"] + ":" + AllTrim(Str(oU["PORT"])) + cEndpoint

// Pagina de detalhe de um server individual da tabela do broker --
// padrao real observado nas fixtures (ver tests/fixtures/broker_http_ok.
// html): /TOTVS_BROKER_QUERY/ServerStatus/<hostporta do server>, sempre
// sob o host:porta da UNIDADE (o broker que responde), nao do server em
// si.
User Function MonUrlPaginaServer(oU, oS)
Return "http://" + oU["HOST"] + ":" + AllTrim(Str(oU["PORT"])) + "/TOTVS_BROKER_QUERY/ServerStatus/" + oS["HOSTPORTA"]

User Function MonLinhaChecagem(cNome, cHost, nPort, lUp, nLatenciaMs)
    Local cHtml := "<tr>"

    cHtml += "<td>" + cNome + "</td>"
    cHtml += "<td>" + cHost + ":" + AllTrim(Str(nPort)) + "</td>"
    cHtml += "<td>" + MonBadge(IIF(lUp, "UP", "DOWN")) + "</td>"
    cHtml += "<td class='num'>" + AllTrim(Str(Round(nLatenciaMs, 0))) + "</td>"
    cHtml += "</tr>"
Return cHtml

// Mini-grafico dos servers do broker: uma barra por server, altura
// proporcional aos usuarios, cor pelo status -- da pra ver de longe um
// server em quarentena ou um desequilibrio de carga.
User Function MonBarrasServers(aServers)
    Local nMax := 1
    Local cHtml := "<span class='servers' aria-hidden='true'>"
    Local i

    For i := 1 To Len(aServers)
        nMax := Max(nMax, aServers[i]["USUARIOS"])
    Next
    For i := 1 To Len(aServers)
        cHtml += "<i class='" + Lower(aServers[i]["STATUS"]) + "' style='height:" + ;
            AllTrim(Str(Max(3, Round(26 * aServers[i]["USUARIOS"] / nMax, 0)))) + "px' title='" + ;
            aServers[i]["HOSTPORTA"] + ": " + AllTrim(Str(aServers[i]["USUARIOS"])) + " usuarios'></i>"
    Next
Return cHtml + "</span>"

// Servers do broker que nao estao em operacao (quarentena, desabilitado...).
User Function MonServersFora(aServers)
    Local nFora := 0
    Local i

    For i := 1 To Len(aServers)
        If aServers[i]["STATUS"] != "OK"
            nFora++
        EndIf
    Next
Return nFora

// Linha da unidade na tabela principal. O mini-grafico leva aos detalhes
// dos servers, na secao abaixo da tabela.
User Function MonLinhaUnidade(oU)
    Local aSrv := oU["SERVERS"]
    Local cClasse := ""
    Local cHtml

    If !oU["UP"]
        cClasse := " class='cai'"
    ElseIf MonServersFora(aSrv) > 0
        cClasse := " class='quar'"
    EndIf

    cHtml := "<tr" + cClasse + "><td class='unidade'>" + oU["UNIDADE"] + "</td>"
    cHtml += "<td>" + MonBadge(IIF(oU["UP"], "UP", "DOWN")) + "</td>"
    cHtml += "<td class='col-opc'><a href='" + MonUrlPaginaBroker(oU) + "' target='_blank'>" + oU["HOST"] + ":" + AllTrim(Str(oU["PORT"])) + "</a></td>"
    // Fora do ar nao ha latencia nem sessoes medidas: traco, nao zero.
    If oU["UP"]
        cHtml += "<td class='num'>" + AllTrim(Str(Round(oU["LATENCIAMS"], 0))) + "</td>"
        cHtml += "<td class='num'>" + AllTrim(Str(oU["SESSOESATIVAS"])) + "</td>"
        cHtml += "<td class='num col-opc'>" + AllTrim(Str(oU["CONEXOESATIVAS"])) + "</td><td>"
    Else
        cHtml += "<td class='num'>&ndash;</td><td class='num'>&ndash;</td><td class='num col-opc'>&ndash;</td><td>"
    EndIf
    If Len(aSrv) > 0
        cHtml += "<a class='carga' href='#srv-" + oU["UNIDADE"] + "' title='Ver os servers de " + oU["UNIDADE"] + "'>" + MonBarrasServers(aSrv) + "</a>"
    EndIf
Return cHtml + "</td></tr>"

// Bloco recolhivel com os servers de uma unidade; ja vem aberto quando
// algum server esta fora de operacao.
User Function MonDetalheServers(oU)
    Local aSrv := oU["SERVERS"]
    Local nFora := MonServersFora(aSrv)
    Local cHtml
    Local oS
    Local i

    cHtml := "<details id='srv-" + oU["UNIDADE"] + "'" + IIF(nFora > 0, " open", "") + ">" + ;
        "<summary><b>" + oU["UNIDADE"] + "</b> " + AllTrim(Str(Len(aSrv))) + " servers" + ;
        IIF(nFora > 0, ", " + AllTrim(Str(nFora)) + " fora de opera&ccedil;&atilde;o", "") + "</summary>"
    cHtml += "<table><tr><th>Server</th><th>Status</th><th class='num'>Usu&aacute;rios</th>" + ;
        "<th class='num'>Mem&oacute;ria</th><th class='num'>CPU</th></tr>"
    For i := 1 To Len(aSrv)
        oS := aSrv[i]
        cHtml += "<tr><td><a href='" + MonUrlPaginaServer(oU, oS) + "' target='_blank'>" + oS["HOSTPORTA"] + "</a></td>"
        cHtml += "<td>" + MonBadge(oS["STATUS"]) + "</td>"
        cHtml += "<td class='num'>" + AllTrim(Str(oS["USUARIOS"])) + "</td>"
        cHtml += "<td class='num'>" + MonGB(oS["MEMORIAKB"]) + "</td>"
        cHtml += "<td class='num'>" + AllTrim(Str(oS["CPU"])) + "%</td></tr>"
    Next
Return cHtml + "</table></details>"

// Pagina com so a faixa de estado -- antes do primeiro ciclo e com
// dashboard.json ilegivel. Recarrega sozinha.
User Function MonPaginaEspera(cTitulo, cDetalhe)
Return "<!doctype html><html><head><meta charset='utf-8'>" + ;
    "<meta name='viewport' content='width=device-width,initial-scale=1'>" + ;
    "<meta http-equiv='refresh' content='10'><title>Monitor Protheus</title>" + ;
    "<style>" + MonCssBase() + "</style></head><body>" + ;
    MonTopo("Monitor Protheus", "/") + ;
    "<main><p class='estado espera'>" + cTitulo + "<small>" + cDetalhe + "</small></p></main></body></html>"

User Function MonGerarDashboardHtml(oDash)
    Local nIntervalo := IIF(oDash:HasProperty("INTERVALOSEGUNDOS") .And. oDash["INTERVALOSEGUNDOS"] > 0, oDash["INTERVALOSEGUNDOS"], 30)
    Local cHtml := "<!doctype html><html><head><meta charset='utf-8'>" + ;
        "<meta name='viewport' content='width=device-width,initial-scale=1'>" + ;
        "<meta http-equiv='refresh' content='" + AllTrim(Str(nIntervalo)) + "'>" + ;
        "<title>Monitor Protheus - Ortobom</title>" + ;
        "<style>" + MonCssBase() + "</style>" + ;
        "</head><body>"
    Local aUnidades := oDash["UNIDADES"]
    Local aDbaccess := oDash["DBACCESS"]
    Local oLicense  := oDash["LICENSESERVER"]
    Local cCaidas := ""
    Local cAtual := " Atualizado em " + oDash["ATUALIZADOEM"] + ", recarrega a cada " + AllTrim(Str(nIntervalo)) + " s."
    Local nUp := 0
    Local cLinhasOk := ""
    Local cLinhasCaidas := ""
    Local cDetFora := ""
    Local cDetOk := ""
    Local oU
    Local i

    // Unidades fora do ar sobem para o topo da tabela.
    For i := 1 To Len(aUnidades)
        oU := aUnidades[i]
        If oU["UP"]
            nUp++
            cLinhasOk += MonLinhaUnidade(oU)
        Else
            cCaidas += IIF(cCaidas == "", "", ", ") + oU["UNIDADE"]
            cLinhasCaidas += MonLinhaUnidade(oU)
        EndIf
        If Len(oU["SERVERS"]) > 0
            If MonServersFora(oU["SERVERS"]) > 0
                cDetFora += MonDetalheServers(oU)
            Else
                cDetOk += MonDetalheServers(oU)
            EndIf
        EndIf
    Next

    cHtml += MonTopo("Monitor Protheus", "/")
    cHtml += "<main>"
    If cCaidas != ""
        cHtml += "<p class='estado alarme' role='alert'>" + cCaidas + " fora do ar" + ;
            "<small>" + AllTrim(Str(nUp)) + " de " + AllTrim(Str(Len(aUnidades))) + " unidades no ar." + cAtual + "</small></p>"
    Else
        cHtml += "<p class='estado'>" + AllTrim(Str(nUp)) + " de " + AllTrim(Str(Len(aUnidades))) + " unidades no ar" + ;
            "<small>" + LTrim(cAtual) + "</small></p>"
    EndIf

    cHtml += "<section class='card'><h2>Unidades</h2>"
    cHtml += "<table><tr><th>Unidade</th><th>Status</th><th class='col-opc'>Broker</th>" + ;
        "<th class='num'>Lat&ecirc;ncia (ms)</th><th class='num'>Sess&otilde;es</th><th class='num col-opc'>Conex&otilde;es</th><th>Usu&aacute;rios por server</th></tr>"
    cHtml += cLinhasCaidas + cLinhasOk
    cHtml += "</table></section>"

    If cDetFora + cDetOk != ""
        cHtml += "<section class='card'><h2>Servers do broker</h2>" + cDetFora + cDetOk + "</section>"
    EndIf

    If ValType(aDbaccess) == "A" .And. Len(aDbaccess) > 0
        cHtml += "<section class='card'><h2>dbaccess</h2><table><tr><th>Unidade</th><th>Host:Porta</th>" + ;
            "<th>Status</th><th class='num'>Lat&ecirc;ncia (ms)</th></tr>"
        For i := 1 To Len(aDbaccess)
            oU := aDbaccess[i]
            cHtml += MonLinhaChecagem(oU["UNIDADE"], oU["HOST"], oU["PORT"], oU["UP"], oU["LATENCIAMS"])
        Next
        cHtml += "</table></section>"
    EndIf

    If ValType(oLicense) $ "JO"
        cHtml += "<section class='card'><h2>License Server</h2><table><tr><th>Nome</th><th>Host:Porta</th><th>Status</th>" + ;
            "<th class='num'>Lat&ecirc;ncia (ms)</th></tr>"
        cHtml += MonLinhaChecagem("License Server", oLicense["HOST"], oLicense["PORT"], oLicense["UP"], oLicense["LATENCIAMS"])
        cHtml += "</table></section>"
    EndIf

    cHtml += "</main></body></html>"
Return cHtml

User Function MonRotaDashboard(oParams, cPathDashboard)
    Local cPath := IIF(cPathDashboard == Nil, "dashboard.json", cPathDashboard)
    Local cJson := MemoRead(cPath)
    Local oDash

    If cJson == ""
        Return {"__RAW_HTTP__", "text/html", ;
            MonPaginaEspera("Sem dados ainda", "O MonitorService grava o resultado ao fim de cada ciclo: aguarde, esta p&aacute;gina recarrega a cada 10 s."), 200}
    EndIf

    oDash := JsonObject():New()
    If ValType(oDash:FromJson(cJson)) == "C"
        Return {"__RAW_HTTP__", "text/html", ;
            MonPaginaEspera("O arquivo dashboard.json est&aacute; corrompido", "Ele &eacute; regravado no pr&oacute;ximo ciclo. Se a mensagem continuar, veja o monitor.log e o espa&ccedil;o em disco."), 200}
    EndIf
Return {"__RAW_HTTP__", "text/html", MonGerarDashboardHtml(oDash), 200}

User Function MonServirDashboard(nPorta)
    Local oServer := WSRestServer():New("MonitorDashboard", "1.0.0")

    oServer:AddRoute("GET", "/", "MonRotaDashboard")
    oServer:AddRoute("GET", "/config", "MonRotaConfigForm")
    oServer:AddRoute("GET", "/config/salvar", "MonRotaConfigSalvar")
    oServer:AddRoute("GET", "/analise", "MonRotaAnalise")
    oServer:Serve(nPorta)
Return Nil
