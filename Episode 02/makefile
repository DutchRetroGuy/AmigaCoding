# Makefile for coding examples
#
# Author: Jeroen Knoester
# Version 1.0
# Revision: 20261207
#
# To use:
# * Replace the value for INSTLOC with the desired installation location
#   for the example
# * Replace the value for SYSTEMDIR with the location of the Amiga NDK (v1.3+)
# * Replace the value for LIBS with the location of the Amiga library file
#   found in the NDK (V1.3+).
#
# Note: make install will attempt to create the directory configured in 
#       INSTLOC if it does not already exist.
# Note: the default assembler is VASM
#       the default linker is VLINK
#       If these are changed, remember to also change the assembler/linker
#       flag values as needed.
# Note: this makefile is created on a Windows system, shell commands are 
#       specific to Windows. Keep this in mind when porting to other systems.


# Setup where executables should be installed and build files located
INSTLOC=amiga\dh0
BUILDLOC=build

# Setup library location
LIBS=-L C:\Users\Development\Desktop\AmigaCoding\Resources\NDK_3.9\Include\linker_libs

# Setup include directories
MAINDIR=
SYSTEMDIR=C:\Users\Development\Desktop\AmigaCoding\Resources\NDK_3.9\Include\include_i

# Setup assembler and linker
ASM=vasmm68k_mot
LNK=vlink

# Setup assembler flags
# NOTE: -nowarn=62 suppresses warnings for unused imported symbols.
ASMFLAGS_BASE=-nowarn=62 -kick1hunks -Fhunk -m68000 -allmp -linedebug
ASMFLAGS_STARTUP=-no-opt -nowarn=62 -kick1hunks -Fhunk -m68010 -allmp -linedebug

# Setup linker flags
LNKFLAGS=$(LIBS) -l amiga -bamigahunk

# Setup required suffixes for make
.SUFFIXES: .asm .o

# Setup generic object directories
GFXDIR=GFX
DATADIR=Data
STARTUPDIR=Startup
SUPPORTDIR=Support

# Setup executable names
CEXAMPLEEXE=Colour_Example
CEXAMPLE1EXE=Copper_Example_1
CEXAMPLE=$(CEXAMPLEEXE)
CEXAMPLE1=$(CEXAMPLE1EXE)

# Setup includes
INCLUDE=-I$(SYSTEMDIR) -I$(GFXDIR) -I$(DATADIR) -I$(SUPPORTDIR)

# Setup assembler flags for individual targets
ASMFLAGS_STD=$(ASMFLAGS_BASE) $(INCLUDE)
ASMFLAGS=$(ASMFLAGS_STD)
ASMFLAGS_STRT=$(ASMFLAGS_STARTUP) $(INCLUDE)

# Objects
GFX=
SUPPORT=$(SUPPORTDIR)\support.o
DATA=
STARTUP=$(STARTUPDIR)\PhotonsMiniWrapper.o
CEXAMPLEOBJS=Colour_Example.o
CEXAMPLE1OBJS=Copper_Example_1.o

# Combined objects
STARTUPOBJECT=$(STARTUP)
GENOBJECTS=$(GFX) $(SUPPORT) $(DATA)
CEXAMPLEOBJECTS=$(CEXAMPLEOBJS)
CEXAMPLE1OBJECTS=$(CEXAMPLE1OBJS)

# Targets
all: $(CEXAMPLEEXE) $(CEXAMPLE1EXE)

install: $(CEXAMPLEEXE) $(CEXAMPLE1EXE)
	if not exist $(INSTLOC) mkdir $(INSTLOC)
	copy /Y 2>NUL $(BUILDLOC)\$(CEXAMPLEEXE) $(INSTLOC)\$(CEXAMPLEEXE)
	copy /Y 2>NUL $(BUILDLOC)\$(CEXAMPLE1EXE) $(INSTLOC)\$(CEXAMPLE1EXE)

clean:
	del /Q /F 2>NUL $(BUILDLOC)\$(CEXAMPLEEXE)
	del /Q /F 2>NUL $(BUILDLOC)\$(CEXAMPLE1EXE)
	del /Q /F 2>NUL $(STARTUPDIR)\*.o
	del /Q /F 2>NUL $(SUPPORTDIR)\*.o
	del /Q /F 2>NUL *.o

	del /Q /F 2>NUL $(INSTLOC)\$(CEXAMPLEEXE)
	del /Q /F 2>NUL $(INSTLOC)\$(CEXAMPLE1EXE)

$(CEXAMPLEEXE): $(GENOBJECTS) $(CEXAMPLEOBJECTS) $(STARTUPOBJECT)
	$(LNK) $(LNKFLAGS) $(STARTUPOBJECT) $(GENOBJECTS) $(CEXAMPLEOBJECTS) -o $(BUILDLOC)\$@

$(CEXAMPLE1EXE): $(GENOBJECTS) $(CEXAMPLE1OBJECTS) $(STARTUPOBJECT)
	$(LNK) $(LNKFLAGS) $(STARTUPOBJECT) $(GENOBJECTS) $(CEXAMPLE1OBJECTS) -o $(BUILDLOC)\$@


# Assemble generic objects
$(SUPPORTDIR)\support.o: $(SUPPORTDIR)\support.asm $(SUPPORTDIR)\support.i
	$(ASM) $(ASMFLAGS) -DBUILD_SUPPORT=1 $< -o $@

# Startup object
$(STARTUPDIR)\PhotonsMiniWrapper.o: $(STARTUPDIR)\PhotonsMiniWrapper.asm
	$(ASM) $(ASMFLAGS_STRT) $< -o $@

# Example objects
Colour_Example.o: Colour_Example.asm Colour_Example.i $(SUPPORTDIR)\debug.i
	$(ASM) $(ASMFLAGS) -DBUILD_EXAMPLE $< -o $@
Copper_Example_1.o: Copper_Example_1.asm Copper_Example.i $(SUPPORTDIR)\debug.i
	$(ASM) $(ASMFLAGS) -DBUILD_EXAMPLE $< -o $@
