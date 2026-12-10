#SingleInstance Force
#NoEnv
SetBatchLines, -1
SetTitleMatchMode, 2
SetKeyDelay, 0, 5

; ============================================================
;  CONFIGURAÇÕES
; ============================================================
contador          := 1
linha             := 1
linhas_por_pagina := 12

titulo_siafi      := "Terminal 3270"
titulo_imprimir   := "Imprimir"
titulo_doro       := "Doro PDF Writer"

TIMEOUT_SIAFI     := 1500  ; Reduzido para não travar 4s se o pixel não mudar
TIMEOUT_DIALOGO   := 3
TIMEOUT_DORO      := 3
TIMEOUT_CRIAR     := 5

; ============================================================
;  INÍCIO
; ============================================================
Loop
{
    InputBox, total_RAs, Quantidade de RAs, Informe a quantidade total de RAs que serão processadas:
    if ErrorLevel
        ExitApp

    if total_RAs is integer
    {
        if (total_RAs > 0)
            break
    }

    MsgBox, 48, Valor inválido, Informe uma quantidade inteira maior que zero.
}

MsgBox, Posicione o cursor na PRIMEIRA linha da lista e clique OK para iniciar.

if !WinExist(titulo_siafi) {
    MsgBox, ERRO: Janela "%titulo_siafi%" não encontrada.
    ExitApp
}

WinActivate, %titulo_siafi%
WinWaitActive, %titulo_siafi%, , 5

Loop
{
    if (contador > total_RAs) {
        MsgBox, Concluído! %total_RAs% RAs processados.
        ExitApp
    }

    ; ---------------------------
    ; VIRAR PÁGINA
    ; ---------------------------
    if (linha > linhas_por_pagina) {
        ControlSend,, {F8}, %titulo_siafi%
        EsperarMudancaTela(TIMEOUT_SIAFI)
        linha := 1
    }

    ; ---------------------------
    ; FOCO + ABRIR DETALHE DO RA
    ; ---------------------------
    ControlSend,, {F2}, %titulo_siafi%
    EsperarMudancaTela(TIMEOUT_SIAFI)
    Sleep, 50

    ; ---------------------------
    ; Ctrl+P → diálogo "Imprimir"
    ; ---------------------------
    ControlSend,, ^p, %titulo_siafi%
    
    WinWait, %titulo_imprimir%, , %TIMEOUT_DIALOGO%
    if !ErrorLevel {
        WinActivate, %titulo_imprimir%
        SendEvent, {Enter}
    }

    ; ---------------------------
    ; Diálogo "Doro PDF Writer" abre
    ; ---------------------------
    WinWait, %titulo_doro%, , %TIMEOUT_DORO%
    if !ErrorLevel {
        WinActivate, %titulo_doro%
        
        nome := Format("{:03d}", contador) . ".pdf"
        SendInput, %nome%{Enter}

        WinWaitClose, %titulo_doro%, , %TIMEOUT_CRIAR%
    }

    ; ---------------------------
    ; VOLTAR PARA A LISTA
    ; ---------------------------
    WinActivate, %titulo_siafi%
    ControlSend,, {F12}, %titulo_siafi%
    EsperarMudancaTela(TIMEOUT_SIAFI)
    Sleep, 50

    ; ---------------------------
    ; PRÓXIMA LINHA (Seta para baixo)
    ; ---------------------------
    ControlSend,, {Down}, %titulo_siafi%
    Sleep, 50 ; Pausa mínima para o cursor avançar sem atrasar o loop

    contador++
    linha++
}

return

; ============================================================
;  FUNÇÃO DE ESPERA REAGENTE
; ============================================================

EsperarMudancaTela(timeout_ms) {
    global titulo_siafi
    WinGetPos, wx, wy, ww, wh, %titulo_siafi%
    
    ; Pega as cores de 2 pontos diferentes para evitar falso negativo
    PixelGetColor, cor1_antes, % wx + (ww // 2), % wy + (wh // 2)
    PixelGetColor, cor2_antes, % wx + (ww // 4), % wy + (wh // 4)
    
    inicio := A_TickCount
    Loop {
        Sleep, 10
        PixelGetColor, cor1_agora, % wx + (ww // 2), % wy + (wh // 2)
        PixelGetColor, cor2_agora, % wx + (ww // 4), % wy + (wh // 4)
        
        if (cor1_agora != cor1_antes || cor2_agora != cor2_antes)
            return true
            
        if (A_TickCount - inicio > timeout_ms)
            return false
    }
}

; ============================================================
;  F9 = Parar a qualquer momento
; ============================================================
F9::
MsgBox, Interrompido no RA %contador% (linha %linha%).
ExitApp
return