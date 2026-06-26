module instruct_mem(
    input  [31:0] pc,
    output [31:0] instr
);
    // 256 words of 32-bit memory (1 Kilo-Byte total)
    reg [31:0] rom [0:255];

    
    initial begin
        
		$readmemh("E:/hdl/final ig/instr_program.mem", rom); // carefull!!, this should be changed according to the testbench
	 end

    // Drop the lowest 2 bits (pc[1:0]) to convert byte address to word address
    assign instr = rom[pc[31:2]];

endmodule