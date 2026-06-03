`timescale 1ns / 1ps

module tb_traffic_light;

    reg clk;
    reg rst_n;
    reg [3:0] sensor_sepi;
    reg [3:0] ambulans;
    
    wire [2:0] lampu_U, lampu_T, lampu_S, lampu_B;

    traffic_light uut (
        .clk(clk), .rst_n(rst_n),
        .sensor_sepi(sensor_sepi), .ambulans(ambulans),
        .lampu_U(lampu_U), .lampu_T(lampu_T),
        .lampu_S(lampu_S), .lampu_B(lampu_B)
    );

    always #5 clk = ~clk; // Periode clock = 10ns

    initial begin
        $dumpfile("traffic_wave.vcd");
        $dumpvars(0, tb_traffic_light);

        // Reset
        clk = 0; rst_n = 0;
        sensor_sepi = 4'b0000; ambulans = 4'b0000;
        #15 rst_n = 1;

        // 1. Biarkan berputar siklus penuh (Utara -> Timur -> Selatan -> Barat -> Utara)
        // Dengan durasi singkat, 1 putaran butuh sekitar 320ns
        #400; 

        // 2. Uji Bypass (Sensor Sepi di Utara)
        // Kita suntikkan saat FSM sedang berada di Utara Hijau (awal simulasi)
        sensor_sepi[0] = 1; // Ubah angka [1] menjadi [0] untuk Utara
        #10 sensor_sepi[0] = 0;
        
        #150;

        // 3. Uji Ambulans (Interupsi dari Barat)
        ambulans[3] = 1; // Ambulans di Barat
        #100 ambulans[3] = 0; 

        #150 $finish;
    end
endmodule