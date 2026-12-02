; =====================================================================
;  UP & DOWN 숫자 맞추기 게임  (MASM + Irvine32 라이브러리)
;  - 1 ~ 100 사이의 난수를 컴퓨터가 정한다
;  - 플레이어는 최대 7번 안에 맞춰야 한다
;  - 틀리면 UP / DOWN 힌트, 7번 안에 맞추면 YOU WIN, 못 맞추면 YOU LOSE
; =====================================================================
INCLUDE Irvine32.inc

MIN_NUM = 1                 ; 상수 정의 (메모리를 차지하지 않는 심볼)
MAX_NUM = 100
MAX_TRY = 7

.data
msgTitle  BYTE "==========================================",0dh,0ah
          BYTE "         UP & DOWN  NUMBER  GAME",0dh,0ah
          BYTE "   Guess the number between 1 and 100.",0dh,0ah
          BYTE "   You have 7 chances!",0dh,0ah
          BYTE "==========================================",0dh,0ah,0
msgTry1   BYTE "[",0
msgTry2   BYTE "/7] Enter your guess: ",0
msgUp     BYTE "   >> UP!    (the answer is BIGGER)",0
msgDown   BYTE "   >> DOWN!  (the answer is SMALLER)",0
msgRange  BYTE "   !! Enter a number from 1 to 100. (not counted)",0
msgWin1   BYTE "   ***  YOU WIN!  ***  You got it in ",0
msgWin2   BYTE " tries.",0
msgLose   BYTE "   ...  YOU LOSE  ...  The answer was ",0
msgAgain  BYTE "Play again? (y/n): ",0
msgBye    BYTE "Thanks for playing!",0

secret    DWORD ?           ; 정답(난수)
tries     DWORD ?           ; 지금까지 사용한 기회 수

.code
main PROC
    call Randomize                  ; 현재 시간으로 난수 시드 초기화

; ---------------------------------------------------------------------
; [1] 새 게임 시작 : 화면 정리 + 난수 생성
; ---------------------------------------------------------------------
NewGame:
    call Clrscr
    mov  eax, white + (black * 16)  ; 글자색 + 배경색*16
    call SetTextColor
    mov  edx, OFFSET msgTitle
    call WriteString
    call Crlf

    mov  eax, MAX_NUM               ; RandomRange(100) -> 0 ~ 99
    call RandomRange
    inc  eax                        ; +1 하여 1 ~ 100
    mov  secret, eax
    mov  tries, 0

; ---------------------------------------------------------------------
; [2] 입력 받기 : "[n/7] Enter your guess: "
; ---------------------------------------------------------------------
GuessLoop:
    mov  eax, white + (black * 16)
    call SetTextColor
    mov  edx, OFFSET msgTry1
    call WriteString
    mov  eax, tries
    inc  eax                        ; 몇 번째 시도인지 (1부터)
    call WriteDec
    mov  edx, OFFSET msgTry2
    call WriteString

    call ReadInt                    ; 키보드 입력 -> EAX (부호 있는 정수)
    jo   BadInput                   ; 숫자가 아니면 OF=1

; ---------------------------------------------------------------------
; [3] 범위 검사 : 1 ~ 100 이 아니면 기회를 차감하지 않음
; ---------------------------------------------------------------------
    cmp  eax, MIN_NUM
    jl   BadInput                   ; 부호 있는 비교 (음수 입력 대비)
    cmp  eax, MAX_NUM
    jg   BadInput

    inc  tries                      ; 올바른 입력만 기회 1 사용

; ---------------------------------------------------------------------
; [4] 정답과 비교 : CMP 가 플래그를 세우고 조건 점프로 분기
; ---------------------------------------------------------------------
    cmp  eax, secret
    je   Win                        ; 같으면  -> 승리
    jl   ShowUp                     ; 입력 < 정답 -> UP

    mov  eax, lightCyan             ; 입력 > 정답 -> DOWN
    call SetTextColor
    mov  edx, OFFSET msgDown
    call WriteString
    call Crlf
    jmp  CheckTries

ShowUp:
    mov  eax, yellow
    call SetTextColor
    mov  edx, OFFSET msgUp
    call WriteString
    call Crlf

; ---------------------------------------------------------------------
; [5] 남은 기회 확인 : 7번을 다 쓰면 패배
; ---------------------------------------------------------------------
CheckTries:
    cmp  tries, MAX_TRY
    jb   GuessLoop                  ; tries < 7 이면 계속
    jmp  Lose

BadInput:
    mov  eax, lightMagenta
    call SetTextColor
    mov  edx, OFFSET msgRange
    call WriteString
    call Crlf
    jmp  GuessLoop                  ; tries 증가 없이 다시 입력

; ---------------------------------------------------------------------
; [6] 결과 출력
; ---------------------------------------------------------------------
Win:
    call Crlf
    mov  eax, lightGreen
    call SetTextColor
    mov  edx, OFFSET msgWin1
    call WriteString
    mov  eax, tries
    call WriteDec
    mov  edx, OFFSET msgWin2
    call WriteString
    call Crlf
    jmp  AskAgain

Lose:
    call Crlf
    mov  eax, lightRed
    call SetTextColor
    mov  edx, OFFSET msgLose
    call WriteString
    mov  eax, secret
    call WriteDec
    call Crlf

; ---------------------------------------------------------------------
; [7] 다시 하기 (y / n)
; ---------------------------------------------------------------------
AskAgain:
    call Crlf
    mov  eax, white + (black * 16)
    call SetTextColor
    mov  edx, OFFSET msgAgain
    call WriteString
    call ReadChar                   ; 한 글자 -> AL (Enter 필요 없음)
    call WriteChar
    call Crlf
    or   al, 20h                    ; 대문자 -> 소문자 (비트 OR)
    cmp  al, 'y'
    je   NewGame

    mov  edx, OFFSET msgBye
    call WriteString
    call Crlf
    exit
main ENDP
END main
