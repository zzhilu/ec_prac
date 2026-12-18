.586
.MODEL FLAT, C

;************************************ SOLUCIÓ BASE *****************************************************

; Funcions definides en C
printChar_C PROTO C, value:SDWORD
gotoxy_C PROTO C, value:SDWORD, value1: SDWORD
getch_C PROTO C
printMessage_C PROTO C


;Subrutines cridades des de C
public C showCursor, showNumber, showMatrix, copyMatrix, shiftNumbers, addPairs, rotateMatrix, onePlay, playGame, insertTile

                         
;Variables utilitzades - declarades en C
extern C m:WORD, mAux:WORD
extern C carac: BYTE, tecla: BYTE
extern C row: DWORD, col: DWORD,rowCursor: DWORD, colCursor: DWORD, rowScreen: DWORD, colScreen: DWORD, rowInsert: DWORD
extern C number: DWORD, score:DWORD, state:DWORD, pos:DWORD

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; 
; Descripció de les variables
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; m:			Matriu de 4x4 shorts que conté l'estat del tauler de joc
; mAux:			Matriu de 4x4 shorts auxiliar
; carac:		Variable on s'emmagatzema el caràcter a imprimir per pantalla
; tecla:		Variable on s'emmagatzema el caràcter llegit del teclat
; row:			Valor numèric de a fila on estem realitzant la jugada (0-3)
; col:			Valor numèric de a columna on estem realitzant la jugada (0-3)
; rowCursor:	Valor numèric de a fila on volem posar el cursor (0-3)
; colCursor:	Valor numèric de a columna on volem posar el cursor (0-3)
; rowScreen:	Fila on volem posicionar el cursor a la pantalla
; colScreen:	Columna on volem posicionar el cursor a la pantalla
; rowInsert:	Fila on farem la següent inserció d'un 2 per proseguir amb la partida
; number:		Nombre que estem tractant per imprimir a pantalla
; score:		puntúació total del joc
; state:		Indica l'estat del joc (1-5)
; pos:			Índex per a accedir a la matriu mBoard (resultat de calcIndex)
; 

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Les subrutines que heu de modificar per la pràctica nivell avançat son:
; showNumber
; addPairs
; gameScore
; gameWin
; gameBlocked
; playGame
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

.code   
   
;;Macros que guardan y recuperan de la pila los registros de proposito general de la arquitectura de 32 bits de Intel    
Push_all macro
	
	push eax
   	push ebx
    push ecx
    push edx
    push esi
    push edi
endm


Pop_all macro

	pop edi
   	pop esi
   	pop edx
   	pop ecx
   	pop ebx
   	pop eax
endm
   
   


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; ATENCIÓ: NO PODEU MODIFICAR AQUESTA RUTINA.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Situar el cursor en una fila i una columna de la pantalla
; en funció de la fila i columna indicats per les variables colScreen i rowScreen
; cridant a la funció gotoxy_C.
;
;Ús de la funció:
;Per fer ús de la funció gotoxy cal guardar els valors de rowScreen,colScreen i després fer la crida
;ex:
;  mov [rowScreen],eax	;carrega el valor de eax a la variable "rowScrenn"
;  mov [colScreen],ebx	;carrega el valor de ebx a la variable "colScrenn"
;  call gotoxy			;posicona el cursor a les coodenadres (rowScrenn,colScrenn) de pantalla
;
; Variables utilitzades: 
; rowScreen:	Fila on volem posicionar el cursor a la pantalla.
; colScreen:	Columna on volem posicionar el cursor a la pantalla.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
gotoxy proc
   push ebp
   mov  ebp, esp
   Push_all

   ; Quan cridem la funció gotoxy_C(int row_num, int col_num) des d'assemblador 
   ; els paràmetres s'han de passar per la pila
      
   mov eax, [colScreen]
   push eax
   mov eax, [rowScreen]
   push eax
   call gotoxy_C
   pop eax
   pop eax 
   
   Pop_all

   mov esp, ebp
   pop ebp
   ret
gotoxy endp

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; ATENCIÓ: NO PODEU MODIFICAR AQUESTA RUTINA.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Mostrar un caràcter, guardat a la variable carac a la pantalla en la posició on està  el cursor,  
; cridant a la funció printChar_C.
;
;Ús de la funció:
; Per fer ús de la funció printch cal guardar el valor ASCII del caràcter que volem imprimer a pantalla
; a la variable "carac" i després fer la crida a la funció
;ex:
;  mov [carac],al	;guarda el valor del registre al (al conté un codi ASCII ) a la variable "carac"
;  call printch		;imprimeix el caracter "carac" a la pantalla a la posició actual del cursor	
;
; Variables utilitzades: 
; carac:		Variable on s'emmagatzema el caràcter a imprimir per pantalla
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
printch proc
   push ebp
   mov  ebp, esp
   ;guardem l'estat dels registres del processador perqué
   ;les funcions de C no mantenen l'estat dels registres.
   
   
   Push_all
   

   ; Quan cridem la funció  printch_C(char c) des d'assemblador, 
 
   xor eax,eax			;esborrar eax
   mov  al, [carac]		;pasar el valor de carac al registre de 8bits 'al'
   push eax 
   call printChar_C		;Crida la funció de 'c' per imprimir el caracter a la posició del cursor
 
   pop eax
   Pop_all

   mov esp, ebp
   pop ebp
   ret
printch endp

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; ATENCIÓ: NO  PODEU MODIFICAR AQUESTA RUTINA. 
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Llegir un caràcter de teclat cridant a la funció getch_C i deixar-lo a la variable tecla.
;
;Ús de la funció:
; Per fer ús de la funció getch cal fer la crida a la funció i després es pot recuperar el valor de
; la tecla pulsada a la variable tecla
;ex:
;  call getch		;captura un caracter de teclat i el guarda a la variable "tecla"
;  mov al,[tecla]	;porta el valor de la variable tecla al registre al
;
; Variables utilitzades: 
; tecla:		Variable on s'emmagatzema el caràcter llegit del teclat
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
getch proc
   push ebp
   mov  ebp, esp
    
   Push_all

   call getch_C
   mov [tecla],al
 
   Pop_all

   mov esp, ebp
   pop ebp
   ret
getch endp


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; ATENCIÓ;  A PARTIR D'AQUÍ HEU D'IMPLEMENTAR LES SUBRUTINES VOSLATRES
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Rutina: showCursor
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; A partir de la posició de la matriu row i col calcular la posició que ha d'ocupar aquesta 
; component a la pantalla i posicionar el cursor a la posició corresponent posant els valors
; adequats a rowScreen i colScreen, i després cridant a la subrutina gotoxy.
;
; La posició a la pantalla (rowScreen, colScreen) que correspon al component (row, col) de la matriu
; ve determinada per les equacions:
; 
; 		rowScreen = row*2 + 10
; 		colScreen = col*9 + 13
;
; HEU DE TENIR EN COMPTE EL TIPUS DE LES VARIABLES 
; PER A DETERMINAR ELS REGISTRES QUE HEU DE FER SERVIR
;
; Variables utilitzades:   
; row:			Valor numèric de a fila on estem realitzant la jugada (0-3)
; col:			Valor numèric de a columna on estem realitzant la jugada (0-3)
; rowScreen:	Fila on volem posicionar el cursor a la pantalla
; colScreen:	Columna on volem posicionar el cursor a la pantalla
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
showCursor proc
    push ebp
	mov  ebp, esp
	;Inici codi d'alumne de la rutina
	Push_all            ; Guardem registres generals (eax, ebx, ecx, edx, esi, edi)

    ; 1. rowScreen = row * 2 + 10
    mov eax, [row]      ; Carreguem la variable global 'row' (DWORD) en eax
    shl eax, 1          ; desplaçament a l'esquerra per 1 (en binari, equival a multiplicar per 2)
    add eax, 10         ; sumem 10 a eax
    mov [rowScreen], eax; Guardem el resultat en 'rowScreen'

    ; 2. colScreen = col * 9 + 13
    mov eax, [col]      ; Carreguem la variable global 'col' (DWORD) en eax
    imul eax, 9         ; Multipliquem eax per 9
    add eax, 13         ; sumem 13
    mov [colScreen], eax; Guardem a 'colScreen'

    ; 3. Posicionar el cursor en pantalla
    call gotoxy         ; Crida a gotoxy (que llegeix rowScreen y colScreen)

    Pop_all             ; Restaurem els registres inicialment guardats


	;Fi codi d'alumne de la rutina
	mov esp, ebp
	pop ebp
	ret

showCursor endp

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Rutina: calcIndex
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Aquesta subrutina serveix per a poder accedir a les components de la matriu.
; Calcula l’índex per a accedir a la matriu m en assemblador.
; m[row][col] en C, és [mBoard+pos] en assemblador.
;
;			pos = (row*4 + col ) * TamanyDeDadaEnBytes.
;
; En el nostre cas TamanyDeDadaEnBytes serà 2 perquè m es una matriu de shorts
; i els bytes ocupen una posició de memòria.
;
; Variables utilitzades:
; row:			Valor numèric de a fila on estem realitzant la jugada (0-3)
; col:			Valor numèric de a columna on estem realitzant la jugada (0-3)
; pos:			Índex per a accedir a la matriu m (resultat de calcIndex)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
calcIndex proc
	push ebp
	mov  ebp, esp
	;Inici 
	
	Push_all

	; eax = row
	mov eax, [row]
	shl eax, 2          ; eax = row * 4
	add eax, [col]      ; eax = (row * 4) + col
	shl eax, 1          ; eax = ((row * 4) + col) * 2
	
	mov [pos], eax      ; guardem index resultant a la variable global pos
	Pop_all

 	;Fi
	mov esp, ebp
	pop ebp
	ret

calcIndex endp

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Rutina: showNumber
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Mostrar per pantalla, a la posició del tauler corresponent, un valor sencer emmagatzemat
; a la variable number de tipus int (DWORD) de 4 dígits (number <= 9999).
; Si (number) és més gran que 9999 canviarem el valor a 9999.
; Per a poder treure per pantalla un valor numèric cal convertir-lo al conjunt de caràcters ASCII
; que representen aquest valor. 
;Per exemple;
; Per mostar el nombre 1234 cal imprimir per pantalla els caràcters '1', '2', '3' i '4',un darrera l'altre.
; Si el número no té 4 dígits, els dígits de més a l'esquerra no s'han de mostrar.
; Per exemple el nombre 23 ha de ser ' ', ' ', '2' i '3'
; Si el nombre que hem de represetar és 0, s'han d'imprimir 4 espais ' ', ' ', ' ' i ' '.
; Hi ha diverses formes de fer aquest procés, però totes necessiten dividions per 10 (o potències de 10).
; S'han de mostrar els dígits (caràcter ASCII) a partir de la posició corresponent a row i col.
; Per a posicionar el cursor cal cridar a la subrutina showCursor i per a mostrar els caràcters
; a la subrutina printch.
; Quan es crida a la subrutina printch es treu un caràcter per pantalla i el cursor avança de forma
; automàtica a la posició següent de forma que no cal tornar a posicionar el cursor
;
; Variables utilitzades:   
; number:		Nombre que estem tractant per imprimir a pantalla
; row:			Valor numèric de a fila on estem realitzant la jugada (0-3)
; col:			Valor numèric de a columna on estem realitzant la jugada (0-3)
; rowScreen:	Fila on volem posicionar el cursor a la pantalla
; colScreen:	Columna on volem posicionar el cursor a la pantalla
; carac:		Variable on s'emmagatzema el caràcter a imprimir per pantalla
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

showNumber proc
    push ebp
	mov  ebp, esp
	;Inici codi d'alumne de la rutina

	Push_all

	call showCursor

	mov  eax, [number]
	cmp  eax, 99999
	jle  sn_comprova_zero
	mov  eax, 99999
	mov  [number], eax

sn_comprova_zero:
	cmp  eax, 0
	jne  sn_converteix_digits

	mov  byte ptr [carac], ' '
	call printch
	call printch
	call printch
	call printch
	call printch
	jmp  sn_fi

sn_converteix_digits:
	mov  ebx, 10

	; Unitats (1r push -> últim pop)
	xor  edx, edx
	div  ebx
	add  dl, '0'
	push edx

	; Desenes
	xor  edx, edx
	div  ebx
	add  dl, '0'
	push edx

	; Centenes
	xor  edx, edx
	div  ebx
	add  dl, '0'
	push edx

	; Milers
	xor  edx, edx
	div  ebx
	add  dl, '0'
	push edx

	; Desenes de miler (últim push -> 1r pop)
	xor  edx, edx
	div  ebx
	add  dl, '0'
	push edx

	; 1r dígit: desenes de miler
	pop  eax
	cmp  al, '0'
	jne  sn_imprimeix_dm
	mov  al, ' '
sn_imprimeix_dm:
	mov  [carac], al
	call printch

	; 2n dígit: milers
	pop  eax
	cmp  al, '0'
	jne  sn_imprimeix_m
	cmp  byte ptr [carac], ' '
	jne  sn_imprimeix_m
	mov  al, ' '
sn_imprimeix_m:
	mov  [carac], al
	call printch

	; 3r dígit: centenes
	pop  eax
	cmp  al, '0'
	jne  sn_imprimeix_c
	cmp  byte ptr [carac], ' '
	jne  sn_imprimeix_c
	mov  al, ' '
sn_imprimeix_c:
	mov  [carac], al
	call printch

	; 4t dígit: desenes
	pop  eax
	cmp  al, '0'
	jne  sn_imprimeix_d
	cmp  byte ptr [carac], ' '
	jne  sn_imprimeix_d
	mov  al, ' '
sn_imprimeix_d:
	mov  [carac], al
	call printch

	; 5è dígit: unitats (sempre es mostra el seu caràcter)
	pop  eax
	mov  [carac], al
	call printch

sn_fi:
	Pop_all

	;Fi codi d'alumne de la rutina
	mov esp, ebp
	pop ebp
	ret

showNumber endp

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Rutina: showMatrix
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Mostrar el contingut de la matriu (m) al Tauler de Joc 
; S'ha de recórrer tota la matriu (m), i per a cada element de la matriu
; posicionar el cursor a la pantalla i mostrar el número d'aquella posició de la matriu.
;
; Per a posicionar el cursor heu de recorrer totes les files i columnes de la matriu de 1 en 1
; Alhora, heu d'anar passant d'element en element incrementant l'índex d'accés a la matriu
; de dos en dos perquè les dades son de tipus short.
; Un cop que teniu la fila (row) i columna (col) i el valor posat a (number)
; heu de cridar a showCursor i showNumber.
;
; Variables  utilitzades:   
; number:		Nombre que estem tractant per imprimir a pantalla
; row:			Valor numèric de a fila on estem realitzant la jugada (0-3)
; col:			Valor numèric de a columna on estem realitzant la jugada (0-3)
; rowScreen:	Fila on volem posicionar el cursor a la pantalla
; colScreen:	Columna on volem posicionar el cursor a la pantalla
; m:			Matriu de 4x4 shorts que conté l'estat del tauler de joc
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

showMatrix proc
    push ebp
	mov  ebp, esp

	Push_all

    mov DWORD PTR [row], 0

filaMatrix:
    mov DWORD PTR [col], 0

colMatrix:
    call calcIndex
    mov esi, [pos]

    mov eax, 0
    mov ax, [m + esi]
    mov [number], eax

    call showNumber

    inc DWORD PTR [col]
    cmp DWORD PTR [col], 4
    jne colMatrix

    inc DWORD PTR [row]
    cmp DWORD PTR [row], 4
    jne filaMatrix

    Pop_all
	mov esp, ebp
	pop ebp
	ret

showMatrix endp


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Rutina: copyMatrix
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Copiar els valors de la matriu (mAux) a la matriu (m).
; La matriu (mAux) no s'ha de modificar, 
; els canvis s'han de fer a la matriu (m).
; Per recórrer la matriu en assemblador l'índex va de 0 (posició [0][0])
; a 30 (posició [3][3]) amb increments de 2 perquè les dades son de 
; tipus short(WORD) 2 bytes.
; No cal mostrar la matriu.
;
; Variables utilitzades:   
; m:		Matriu de 4x4 shorts que conté l'estat del tauler de joc
; mAux: 	Matriu amb els nombres rotats a la dreta.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; 
copyMatrix proc
    push ebp
	mov  ebp, esp
	;Inici codi d'alumne de la rutina

	Push_all

    mov esi, 0

bucleCopy:
    mov ax, [mAux + esi]

    mov [m + esi], ax
    add esi, 2
    cmp esi, 32
    jne bucleCopy

    Pop_all

	;Fi codi d'alumne de la rutina
	mov esp, ebp
	pop ebp
	ret
copyMatrix endp

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Rutina: shiftNumbers
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Desplaça a la dreta els números de cada fila de la matriu (m), mantenint l'ordre dels números
; i posant els zeros a l'esquerra.
; Recórrer la matriu per files de dreta a esquerra i de baix a dalt.
; Per recórrer la matriu en assemblador, en aquest cas, l'índex va de la
; posició 30 (posició [3][3]) a la 0 (posició [0][0]) amb decrements de
; 2 perquè les dades son de tipus short(WORD) 2 bytes.
; Si es desplaça un número (NO ELS ZEROS), posarem la variable (state) a '2'.
; A cada fila, si troba un 0, mira si hi ha un número diferent de zero,
; a la mateixa fila per a posar-lo en aquella posició.
; Si una fila de la matriu és: [2,0,4,0] i state = '1', quedarà [0,0,2,4] 
; i state = '2'.
; Els canvis s'han de fer sobre la mateixa matriu.
;
; Variables globals utilitzades:   
; m:			Matriu de 4x4 shorts que conté l'estat del tauler de joc
; state:		Indica l'estat del joc (1-5) ('2': S'han fet moviments).
; mAux:         Matriu de suport on posar els nombres rotats a la dreta.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
shiftNumbers proc
   push ebp
   mov  ebp, esp 
	;Inici codi d'alumne de la rutina
	
	Push_all
	;empezar por el ultimo elemento de la matriz, abajo a la derecha
	mov ecx, 30

filaShift:
	;;esi guarda la posicion actual que estamos revisando
	mov esi, ecx
	;edi guarda el pos para siguiente valor!=0
	mov edi,ecx
	;guardar el ebx (vector del ultimo elemento de la fila) valor del ecx
	mov ebx, ecx
	;restar ebx, que es el numero del ultimo elemento de la fila
	sub ebx, 6

colShift:
	;leer numero actual
	mov ax, WORD PTR [m+esi]
	;comparar ax es 0?
	cmp ax,0
	;si es 0, salta
	je esZero
	;comparar si edi==esi, si el numero esta en la pos correcta
	cmp edi,esi
	je noMoure

	;si no es 0， mover el valor actual a pos guardaro
	mov WORD PTR [m+edi], ax
	;en el pos actual guardar un 0
	mov WORD PTR [m+esi], 0
	;como que sigue el juego y hay cambio, state='2'=char 2
	mov BYTE PTR[state],'2'

noMoure:
	;la posicion edi ya esta ocupada, mover edi hacia la izquierda
	sub edi,2

esZero:
	;si es 0, esi -2 (mover hacía izquierda)
	sub esi,2

	;esi>=ebx porque tiene que revisar el vector actual, entonces tiene que ser estrictamente peque que ebx
	;si aun esta en la misma col, sigue el proceso de revisar
	cmp esi,ebx
	jge colShift

	;pasar a la fila anterior
	sub ecx,8

	;si aun quedan filas, seguir con la fila anterior
	cmp ecx,6
	jge filaShift

	Pop_all

	;Fi codi d'alumne de la rutina
   mov esp, ebp
   pop ebp
   ret

shiftNumbers endp


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Rutina: addPairs
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Aparellar nombres iguals des de la dreta de la matriu (m).
; Recórrer la matriu per files de dreta a esquerra i de baix a dalt. 
; Quan es trobi una parella, dos caselles consecutives amb el mateix número, ajuntem la parella
; posant la suma de la parella a la casella de la dreta i un 0 a la casella de l'esquerra.
;Per exemple:
; Si una fila de la matriu és: [8,4,4,2] i state = 1'', 
; quedarà [8,0,8,2] i state = '2'.
; Per recórrer la matriu en assemblador, en aquest cas, l'índex va de la
; posició 30 (posició [3][3]) a la 0 (posició [0][0]) amb increments de 
; 2 perquè les dades son de tipus short(WORD) 2 bytes.
; Els canvis s'han de fer sobre la mateixa matriu.
; No s'ha de mostrar la matriu.
;
; Variables utilitzades:   
; m:			Matriu de 4x4 shorts que conté l'estat del tauler de joc
; state:		Indica l'estat del joc (1-5). ('2': S'han fet moviments).
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
addPairs proc
	push ebp
	mov  ebp, esp
	;Inici codi d'alumne de la rutina

	Push_all
	;ecx guarda la posicion del elemento mas a la derecha de la fila
	mov ecx,30

	filaPair:
	;reg del elemento derecha de comparacion
	mov esi,ecx
	;ebx guarda la posicion del primer elemento de la fila
	mov ebx, ecx
	sub ebx, 6

	colPair:
	;si llegamos al primer elemento, ya no hay otro a la izquierda para comparar
	cmp esi, ebx
	je filaFin
	;guardar el elemento de la derecha
	mov ax, WORD PTR [m+esi]
	;guardar el elemento de la izquierda
	mov dx, WORD PTR [m+esi-2]
	cmp ax,dx
	jne nextPair

	cmp ax,0
	je nextPair

	add ax,dx

	;Actualitzar la puntuacio
	mov edx, 0
	mov dx ,ax
	add score ,edx

	
	
	;guardar la suma en la posicion de la derecha
	mov WORD PTR [m+esi], ax
	mov WORD PTR [m+esi-2], 0
	sub esi, 2
	;se ha producido un cambio en la matriz
	mov BYTE PTR[state],'2'
	jmp colPair

	nextPair:
	sub esi, 2
	jmp colPair

	filaFin:
	;pasar a la fila anterior
	sub ecx, 8
	;si aun quedan filas, seguir
	cmp ecx, 6
	jge filaPair

	Pop_all

 	;Fi codi d'alumne de la rutina
	mov esp, ebp
	pop ebp
	ret

addPairs endp

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Rutina: rotateMatrix
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;     
; Rotar a la dreta la matriu (m), sobre la matriu (mAux). 
; La primera fila passa a ser la quarta columna, la segona fila passa 
; a ser la tercera columna, la tercera fila passa a ser la segona 
; columna i la quarta fila passa a ser la primer columna.
; A l'enunciat s'explica en més detall com fer la rotació.
; NOTA: NO és el mateix que fer la matriu transposada.
; La matriu (m) no s'ha de modificar, els canvis s'han de fer a la matriu (mAux).
; Per a accedir a una posició concreta de la matriu des d'assemblador 
; cal tindre en compte que l'índex és:
; index_origen=(fila*DimMatrix+columna)*2)
; Es multipliquem per 2 perquè les dades son de tipus short 2 bytes.
; L'element [i][j] de la matriu original va a la posició rotada amb índex
; índex_rotat = (columna*DimMatrix+DimMatrix-1-fila)*2
; Un cop s'ha fet la rotació, copiar la matriu (mAux) a la matriu (m)
; cridant la subrutina copyMatrix.
; No s'ha de mostrar la matriu.
; 
; Variables utilitzades:   
; m:			Matriu de 4x4 shorts que conté l'estat del tauler de joc
; mAux:			Matriu de 4x4 shorts auxiliar
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
rotateMatrix proc
	push ebp
	mov  ebp, esp
	;Inici codi d'alumne de la rutina
	 Push_all

    mov ecx, 0

    bucle_fila_rotate:
        mov edx, 0

    bucle_columna_rotate:

        mov esi, ecx
        imul esi, 4
        add esi, edx
        imul esi, 2

        mov edi, edx

        mov ebx, 3
        sub ebx, ecx

        imul edi, 4
        add edi, ebx
        imul edi, 2

        mov ax, [m+esi]
        mov [mAux+edi], ax

        add edx, 1
        cmp edx, 4
        jl bucle_columna_rotate

        add ecx, 1
        cmp ecx, 4
        jl bucle_fila_rotate

        call copyMatrix

    Pop_all
 	;Fi codi d'alumne de la rutina
	mov esp, ebp
	pop ebp
	ret

rotateMatrix endp


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Rutina: insertTile
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; En aquesta subrutina s'insereix un nou element a la columna de més a l'esquerra
; de la matriu. L'element a inserir és sempre un valor 2.
; La fila en la que s'insereix l'element es va variant de forma
; rotativa, començant per la fila 0 al començament del programa.
; La següent vegada a la fila 1, i així successivament.
; Si la posició corresponent està plena es passa a la fila següent.
; Si no es pot inserir perquè estan les 4 posicions plenes
; es posa la variable (state) a 4.
;
; Variables globals utilitzades:   
; m:			Matriu de 4x4 shorts que conté l'estat del tauler de joc
; rowInsert:	Fila on farem la següent inserció d'un 2 per proseguir amb la partida
; state:		Indica l'estat del joc (1-5) ('4': NO S'ha pogut inserir --> matriu plena)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

insertTile proc
	push ebp
	mov  ebp, esp
	;Inici codi d'alumne de la rutina

	Push_all

    mov ecx, 0

	canvi_fila:
	 ;EAX=actual rowInsert, ESI=actual offset que cal revisar, ECX=num column revisat
	 cmp ecx, 4
	 jge fi_sense_insertar

	 ;calcular offset
	 mov eax, [rowInsert]
	 imul eax, 8
	 mov esi, eax

	 mov ax, [m+esi]
	 cmp ax, 0
	 je inserir_valor

	 mov eax, [rowInsert]
	 inc eax
	 cmp eax, 4
	 jl guardar_fila
	 mov eax, 0

	guardar_fila:
	 mov [rowInsert],eax
	 inc ecx
	 jmp canvi_fila

	inserir_valor:
	 mov ax, 2
	 mov [m+esi], ax

	 ;actualitzar posicio per la proxima inserttile
	 mov eax, [rowInsert]
	 inc eax
	 cmp eax, 4
	 jl guardar_seguent
	 mov eax, 0

	guardar_seguent:
	 mov [rowInsert], eax
	 jmp fi_insertat

    fi_sense_insertar:
	 mov al, '4'
	 mov BYTE PTR [state], al

	fi_insertat:
	 Pop_all

 	;Fi codi d'alumne de la rutina
	mov esp, ebp
	pop ebp
	ret

insertTile endp


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Rutina: gameWin
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; En aquesta subrutina es comprova si s'ha aconseguit un 2048
; en fer un moviment.
; Si s'ha assolit un valor 2048, la variable (state) es posa a '3'. 
;
; Variables globals utilitzades:   
; m:			Matriu de 4x4 shorts que conté l'estat del tauler de joc
; state:		Indica l'estat del joc (1-5). ('3': partida guanyada)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; 
gameWin proc
	push ebp
	mov  ebp, esp
	;Inici codi d'alumne de la rutina
	   Push_all
    mov esi, 0

    bucleWin:
        
        mov ax, [m + esi]

        ;Comprovar si es 2048
        cmp ax, 2048
        je guanyat

        ;Passar al seguent element
        add esi, 2

        ;Comprovar si hem recorregut tota la matriu
        cmp esi, 32
        jl bucleWin

        jmp fiWin

    guanyat:
        mov BYTE PTR [state], '3'

    fiWin:

	Pop_all
 	;Fi codi d'alumne de la rutina
	mov esp, ebp
	pop ebp
	ret

gameWin endp



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Rutina: gameBlocked
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; En aquesta subrutina es comprova si el tauler està bloquejat i
; i per tant no es poden fer moviments.
; Per determinar que el tauler està blocat, cal mirar totes les possibles
; parelles laterals i verticals, si el tauler és ple i no hi ha cap 
; parella possible, el joc està bloquejat i la partida perduda.
;
; Posarem la variable state a ‘5’ – taulell bloquejat, has perdut
;
; Variables globals utilitzades:   
; m:			Matriu de 4x4 shorts que conté l'estat del tauler de joc
; state:		Indica l'estat del joc (1-5). ('5': partida bloquejada)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  
gameBlocked proc
	push ebp
	mov  ebp, esp
	;Inici codi d'alumne de la rutina

	
	Push_all

	;esi=num actual
	mov esi, 0

bucle1:
     cmp esi, 32
	 jge bucle2_ini
     mov ax, WORD PTR[m+esi]
	 cmp ax, 0
	 je fi_nobloquejat
	 add esi, 2
	 jmp bucle1

bucle2_ini:
     mov esi, 0


bucle2:
     ;compara si ha revisat tots
     cmp esi, 32
	 jge fi_bloquejat

     mov ax, WORD PTR[m+esi]

	 mov ebx, esi  ;comprovar si és la ultima de la fila
	 and ebx, 7
	 cmp ebx, 6
	 je vertical

	 mov dx, WORD PTR[m+esi+2] ;horitzontal
	 cmp ax, dx
	 je fi_nobloquejat  ;si igual acaba la revisio

vertical:
     cmp esi, 24
	 jge seguent

	 mov dx, WORD PTR[m+esi+8]
	 cmp ax, dx
	 je fi_nobloquejat

seguent:
	 add esi, 2
	 jmp bucle2


fi_bloquejat:
     mov al, '5'
     mov BYTE PTR[state], al

fi_nobloquejat:

    Pop_all


 	;Fi codi d'alumne de la rutina
	mov esp, ebp
	pop ebp
	ret

gameBlocked endp



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Rutina: onePlay
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; En primer lloc cal mostrar la matriu al tauler cridant a showMatrix.
; Llegir una tecla cridant la subrutina getch, que es guarda a la variable (carac).
; Segons la tecla llegida cridarem a les subrutines corresponents.
;    ['i' (amunt),'j'(esquerra),'k' (avall) o 'l'(dreta)] 
; Desplaçar els números i fer les parelles segons la direcció triada.
; Segons la tecla premuda, rotar la matriu cridant (rotateMatrix), per
; a poder fer els desplaçaments dels números cap a la dreta 
; (shiftNumbers), fer les parelles cap a la dreta (addPairs) i 
; tornar a desplaçar els nombres cap a la dreta (shiftNumbers) 
; amb les parelles fetes, després seguir rotant cridant (rotateMatrix) 
; fins deixar la matriu en la posició inicial. 
; Per a la tecla 'l' (dreta) no cal fer rotacions, per a la resta 
; s'han de fer 4 rotacions.
;    '<q>Quit' posar (state = '0') per a sortir del joc.
; Si no és cap d'aquestes tecles no fer res.
; Els canvis produïts per aquestes subrutines no s'han de mostrar a la 
; pantalla, per tant, caldrà actualitzar després el tauler cridant la 
; subrutina showMatrix.
;
; Variables globals utilitzades:
; tecla:		Variable on s'emmagatzema el caràcter llegit del teclat
; state:		Indica l'estat del joc (1-5). ('0':sortir (Quit premut), '1':jugar)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

onePlay proc
	push ebp
	mov  ebp, esp
	;Inici codi d'alumne de la rutina

	push eax

	call showMatrix          ; Mostrar el tauler inicial

llegir_tecla:
	call getch               ; Llegir tecla i guardar-la a [tecla]
	mov  al, [tecla]

	cmp  al, 'q'             ; Sortir del joc
	je   opcio_q

	cmp  al, 'i'             ; Amunt (1 rotació + moviment dreta + insertTile + 3 rotacions)
	je   opcio_i

	cmp  al, 'j'             ; Esquerra (2 rotacions + moviment dreta + insertTile + 2 rotacions)
	je   opcio_j

	cmp  al, 'k'             ; Avall (3 rotacions + moviment dreta + insertTile + 1 rotació)
	je   opcio_k

	cmp  al, 'l'             ; Dreta (0 rotacions + moviment dreta + insertTile + 0 rotacions)
	je   opcio_l

	jmp  llegir_tecla        ; Si no és cap tecla vàlida, tornar a esperar

opcio_q:
	mov  byte ptr [state], '0'
	jmp  fi_onePlay

opcio_i:
	call rotateMatrix
	call shiftNumbers
	call addPairs
	call shiftNumbers
	call insertTile
	call rotateMatrix
	call rotateMatrix
	call rotateMatrix
	jmp  actualitzar_tauler

opcio_j:
	call rotateMatrix
	call rotateMatrix
	call shiftNumbers
	call addPairs
	call shiftNumbers
	call insertTile
	call rotateMatrix
	call rotateMatrix
	jmp  actualitzar_tauler

opcio_k:
	call rotateMatrix
	call rotateMatrix
	call rotateMatrix
	call shiftNumbers
	call addPairs
	call shiftNumbers
	call insertTile
	call rotateMatrix
	jmp  actualitzar_tauler

opcio_l:
	call shiftNumbers
	call addPairs
	call shiftNumbers
	call insertTile
	jmp  actualitzar_tauler

actualitzar_tauler:
	call showMatrix          ; Mostrar la matriu actualitzada

fi_onePlay:
	pop  eax

 	;Fi codi d'alumne de la rutina
	mov esp, ebp
	pop ebp
	ret

onePlay endp

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Rutina: gameScore
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; En aquesta rutina mostrarem per pantalla el tanteix actual
; amb un màxim de 99999 punts.
; Això implica modificar la rutina addPairs per actualitzar score.
; També caldrà modificar showNumbers per tal que pugui mostrar
; nombre de fins a 5 digits.
; Les coordenades de pantalla de la línea de score on s'ha de imprimer
; el valor de la puntuació ron rowScreen=18 i colScreen=20
;
; Variables  utilitzades:
; score:		puntúació total del joc
; number:		Nombre que estem tractant per imprimir a pantalla
; rowScreen:	Fila on volem posicionar el cursor a la pantalla
; colScreen:	Columna on volem posicionar el cursor a la pantalla
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
gameScore proc
	push ebp
	mov  ebp, esp
	;Inici codi d'alumne de la rutina

	Push_all

	mov  eax, [score]
	cmp  eax, 99999
	jle  gs_fixa_numero
	mov  eax, 99999

gs_fixa_numero:
	mov  [number], eax

	mov  dword ptr [rowScreen], 18
	mov  dword ptr [colScreen], 20
	call gotoxy

	mov  eax, [number]
	cmp  eax, 0
	jne  gs_converteix_digits

	mov  byte ptr [carac], ' '
	call printch
	call printch
	call printch
	call printch
	call printch
	jmp  gs_fi

gs_converteix_digits:
	mov  ebx, 10

	; Unitats
	xor  edx, edx
	div  ebx
	add  dl, '0'
	push edx

	; Desenes
	xor  edx, edx
	div  ebx
	add  dl, '0'
	push edx

	; Centenes
	xor  edx, edx
	div  ebx
	add  dl, '0'
	push edx

	; Milers
	xor  edx, edx
	div  ebx
	add  dl, '0'
	push edx

	; Desenes de miler
	xor  edx, edx
	div  ebx
	add  dl, '0'
	push edx

	; Desenes de miler
	pop  eax
	cmp  al, '0'
	jne  gs_imprimeix_dm
	mov  al, ' '
gs_imprimeix_dm:
	mov  [carac], al
	call printch

	; Milers
	pop  eax
	cmp  al, '0'
	jne  gs_imprimeix_m
	cmp  byte ptr [carac], ' '
	jne  gs_imprimeix_m
	mov  al, ' '
gs_imprimeix_m:
	mov  [carac], al
	call printch

	; Centenes
	pop  eax
	cmp  al, '0'
	jne  gs_imprimeix_c
	cmp  byte ptr [carac], ' '
	jne  gs_imprimeix_c
	mov  al, ' '
gs_imprimeix_c:
	mov  [carac], al
	call printch

	; Desenes
	pop  eax
	cmp  al, '0'
	jne  gs_imprimeix_d
	cmp  byte ptr [carac], ' '
	jne  gs_imprimeix_d
	mov  al, ' '
gs_imprimeix_d:
	mov  [carac], al
	call printch

	; Unitats
	pop  eax
	mov  [carac], al
	call printch

gs_fi:
	Pop_all

	;Fi codi d'alumne de la rutina
	mov esp, ebp
	pop ebp
	ret

gameScore endp
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Joc del 2048
; Subrutina principal del joc
; Permet jugar al joc del 2048 cridant totes les funcionalitats.
;
; Pseudo codi:
; Inicialitzar estat del joc, (state='1')
; 
; Mentre (state) <> '0'
;   cridar onePlay
;	cridar gameScore
;	cridar gameWin i si state=3 anem a fi
;	cridar gameBlocked i si state=5 anem a fi
;	cridar printMessage_C
; Fi mentre.
; cridar printMessage_C
;
; Mostra un missatge a sota del tauler segons el valor de la variable 
; (state). (cridar la funció printMessage_C).
; Sortir: 
; S'acabat el joc.
;
; Variables  utilitzades:
; (state)		: Estat del joc.
;              '0': Sortir, hem premut la tecla 'ESC').
;              '1': Continuem jugant.
;              '2': Continuem jugant però s'han fet canvis a la matriu.
;			   '3': Has gunayt, has fet 2048
;			   '4': Taulell ple
;              '5': Tauler bloquejat, has perdut
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
playGame proc
	push ebp
	mov  ebp, esp
	;Inici codi d'alumne de la rutina

	Push_all

	mov al, '1'
	mov BYTE PTR [state], al

    bucle:
	 mov al, BYTE PTR [state]
	 cmp al, '0' 
	 je fi
	 call OnePlay
	 call gameScore

	 ;comprovar si ha guanyat 
	 call gameWin
	 mov al, BYTE PTR[state]
	 cmp al, '3' 
	 je fi

	 ;comprovar si està bloquejat
	 call gameBlocked
	 mov al, BYTE PTR[state]
	 cmp al, '5'
	 je fi

	 ;si no, continua jugant
	 call printMessage_C
	 jmp bucle

	fi:
	 call printMessage_C

	Pop_all

 	;Fi codi d'alumne de la rutina
	mov esp, ebp
	pop ebp
	ret

playGame endp



END
