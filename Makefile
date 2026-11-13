#
#       2026-07-01	Peter Schranz
#		From now on only the following hardware is supported
#
#		Q-BUS	DISK Emulator Version 5-1
#		QBUS64	DISK Emulator Version 5-1a
#
#		All other versions and prototypes have either been modified to
#		comply or have been discarded.
#
main : mscpw

.PHONY : install, readflash, verify, mscp, mscpw, rlv, rlvw, release

#
#	QBUS Hardware Version 5.1
#
mscp :
	avrasm2 -fI -o main.hex  -m main.map  -l main.lss  -S main.tmp  -W+ie \
	 -I ../inc \
	 -I ../include  \
	 -i AVR128DB48def.inc \
	 -d main.obj  \
	 -e main.eep \
	 -D mscpemulation \
	 -D lasttag='"'$(shell git describe --tags --abbrev=0 )'"' \
	  main.asm
#
#	Q-BUS Hardware Version 5.1 using wine to run latest avrasm2 from Microchip Studio
#
mscpw :
	MVK_CONFIG_LOG_LEVEL=0 wine ~/windows.exe/avrasm2.exe -fI -o main.hex  -m main.map  -l main.lss  -S main.tmp  -W+ie \
	 -I ../inc \
	 -I ../include  \
	 -i AVR128DB48def.inc \
	 -d main.obj  \
	 -e main.eep \
	 -D mscpemulation \
	 -D lasttag='"'$(shell git describe --tags --abbrev=0 )'"' \
	  main.asm
#
#	RLV12 Emulation
#
rlv :
	avrasm2 -fI -o main.hex  -m main.map  -l main.lss  -S main.tmp  -W+ie \
	 -I ../include  \
	 -I ../inc \
	 -i AVR128DB48def.inc \
	 -d main.obj  \
	 -e main.eep \
	 -D rlv12emulation \
	 -D lasttag='"'$(shell git describe --tags --abbrev=0 )'"' \
	  main.asm

#
#	RLV12 Emulation using wine to run latest avrasm2 from Microchip Studio
#
rlvw :
	MVK_CONFIG_LOG_LEVEL=0 wine ~/windows.exe/avrasm2.exe -fI -o main.hex  -m main.map  -l main.lss  -S main.tmp  -W+ie \
	 -I ../inc \
	 -I ../include  \
	 -i AVR128DB48def.inc \
	 -d main.obj  \
	 -e main.eep \
	 -D rlv12emulation \
	 -D lasttag='"'$(shell git describe --tags --abbrev=0 )'"' \
	  main.asm

#
#
#
release : 
	MVK_CONFIG_LOG_LEVEL=0 wine ~/windows.exe/avrasm2.exe -fI -o main-mscp.hex  -m main.map  -l main.lss  -S main.tmp  -W+ie \
	 -I ../avrasminclude \
	 -I ../include  \
	 -i AVR128DB48def.inc \
	 -d main.obj  \
	 -e main.eep \
	 -D mscpemulation \
	 -D lasttag='"'$(shell git describe --tags --abbrev=0 )'"' \
	  main.asm

	MVK_CONFIG_LOG_LEVEL=0 wine ~/windows.exe/avrasm2.exe -fI -o main-rlv12.hex  -m main.map  -l main.lss  -S main.tmp  -W+ie \
	 -I ../avrasminclude \
	 -I ../include  \
	 -i AVR128DB48def.inc \
	 -d main.obj  \
	 -e main.eep \
	 -D rlv12emulation \
	 -D lasttag='"'$(shell git describe --tags --abbrev=0 )'"' \
	  main.asm

#
#
#
install :
	avrdude -p AVR128DB48 -c atmelice_updi -U flash:w:main.hex
	
verify :
	avrdude -p AVR128DB48 -c atmelice_updi -U flash:v:main.hex
	
readflash :
	avrdude -p AVR128DB48 -c atmelice_updi -U flash:r:main.hex:i

eeprom :
	avrdude -p AVR128DB48 -c atmelice_updi -U eeprom:w:main.eep:i

duboot :
	macro11 -l DUBOOT.LST -o DUBOOT.OBJ DUBOOT.MAC
	perl ~/Tools/obj2bin-master/obj2bin.pl --raw --rt11 --outfile=DUBOOT.BIN DUBOOT.OBJ

dlboot :
	macro11 -l DLBOOT.LST -o DLBOOT.OBJ DLBOOT.MAC
	perl ~/Tools/obj2bin-master/obj2bin.pl --raw --rt11 --outfile=DLBOOT.BIN DLBOOT.OBJ

sram :
	avrdude -p AVR128DB48 -c atmelice_updi -U sram:r:sram.bin:r
