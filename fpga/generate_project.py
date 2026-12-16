from pathlib import Path
p = Path(__file__).parent
hexpins=['G18 F22 E17 L26 L25 J22 H22','M24 Y22 W21 W22 W25 U23 U24','AA25 AA26 Y25 W26 Y26 W27 W28','V21 U21 AB20 AA21 AD24 AF23 Y19','AB19 AA19 AG21 AH21 AE19 AF19 AE18','AD18 AC18 AB18 AH19 AG19 AF18 AH18','AA17 AB16 AA16 AB17 AB15 AA15 AC17','AD17 AE17 AG17 AH17 AF17 AG18 AA14']
pins={'CLOCK_50':'Y2','LCD_EN':'L4','LCD_RS':'M2','LCD_RW':'M1','LCD_ON':'L5'}
for bus,seq in [('KEY','M23 M21 N21 R24'),('SW','AB28 AC28 AC27 AD27 AB27 AC26'),('LEDR','G19 F19 E19 F21'),('LEDG','E21 E22 E25 E24 H21'),('LCD_DATA','L3 L1 L2 K7 K1 K2 M3 M5')]:
    for i,pin in enumerate(seq.split()): pins[f'{bus}[{i}]']=pin
for h,line in enumerate(hexpins):
    for i,pin in enumerate(line.split()): pins[f'HEX{h}[{i}]']=pin
q=['set_global_assignment -name FAMILY "Cyclone IV E"','set_global_assignment -name DEVICE EP4CE115F29C7','set_global_assignment -name TOP_LEVEL_ENTITY de2_vending','set_global_assignment -name VERILOG_FILE de2_vending.v','set_global_assignment -name VERILOG_FILE ../src/vending_core.v','set_global_assignment -name SDC_FILE de2_vending.sdc','set_global_assignment -name PROJECT_OUTPUT_DIRECTORY output_files','set_global_assignment -name NUM_PARALLEL_PROCESSORS 2','set_global_assignment -name RESERVE_ALL_UNUSED_PINS "AS INPUT TRI-STATED"']
for name,pin in pins.items():
    io='3.3-V LVTTL' if name.startswith('LCD') or name=='CLOCK_50' or name=='HEX7[6]' else '2.5 V'
    q.extend([f'set_location_assignment PIN_{pin} -to {name}',f'set_instance_assignment -name IO_STANDARD "{io}" -to {name}'])
(p/'de2_vending.qsf').write_text('\n'.join(q)+'\n')
(p/'de2_vending.qpf').write_text('QUARTUS_VERSION = "25.1std.0"\nPROJECT_REVISION = "de2_vending"\n')
(p/'de2_vending.sdc').write_text('create_clock -name CLOCK_50 -period 20.000 [get_ports {CLOCK_50}]\nderive_clock_uncertainty\n')
