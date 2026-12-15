; $VER: Example.asm 1.0 (06.12.2026)
;
; Example.asm
; This is the most basic form of the example program.
; All it does is wait until the left mouse button is pressed and then exit.
;
; The program contains some extra code which will be re-used in all future
; examples in this series. This code does several things:
;	* it properly stops and restarts the OS
;	* it contains simple routines for waiting until a specific time
;	* it contains a routine to read the joystick, plus the mouse buttons
;	* it contains simple macro's to assist in debugging
;
; The startup/exit code was written by Photon of Scoopex.
; The joystick/mouse reading code is based on code found on eab.abime.net.
; Remaining code was written by me, Jeroen Knoester.
;
; Author: Jeroen Knoester
; Version: 1.0
; Revision: 20261206
;
; Assembled using VASM in Amiga-link mode.
; TAB size = 4 spaces

; Includes (OS includes assume at least NDK 1.3) 
	include exec/types.i
	include	exec/exec.i
	include hardware/custom.i
	include hardware/dmabits.i
	include hardware/intbits.i
	include hardware/cia.i

	include	debug.i
	include Example.i
	include Support.i

; External references
	XREF	WaitEOF
	XREF	WaitRaster
	
; Constants
custombase	EQU	$dff000

; Start of code
		section code,code

		; Main code starts here
_main	lea.l	custombase,a6		; Set A6 to point to the custom chipset
.mainloop
		jsr		WaitEOF				; Wait for the end of the current frame
		bsr		ReadInput			; Read the joystick & mouse buttons

		btst	#10,d7				; Test if the left mouse button is pressed
		beq		.mainloop
		
		; Mouse button was pressed, exit the program		
		rts
; End of File