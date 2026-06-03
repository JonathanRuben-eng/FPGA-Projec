module traffic_light (
    input clk,
    input rst_n,
    input [3:0] sensor_sepi, // Bit 3:Barat, 2:Selatan, 1:Timur, 0:Utara
    input [3:0] ambulans,    
    output reg [2:0] lampu_U,
    output reg [2:0] lampu_T,
    output reg [2:0] lampu_S,
    output reg [2:0] lampu_B
);

    // 1. PERBAIKAN PARAMETER
    parameter U_HIJAU = 0, U_KUNING = 1,
              T_HIJAU = 2, T_KUNING = 3,
              S_HIJAU = 4, S_KUNING = 5,
              B_HIJAU = 6, B_KUNING = 7,
              DARURAT = 8,
              KUNING_DARURAT = 9; 
              
    parameter DURASI_HIJAU = 5;
    parameter DURASI_KUNING = 2;

    reg [3:0] state, next_state, return_state;
    reg [7:0] counter;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= U_HIJAU;
            counter <= 0;
            return_state <= U_HIJAU;
        end else begin
            
            // Jika ADA interupsi ambulans
            if (ambulans != 4'b0000) begin
                if (state != DARURAT && state != KUNING_DARURAT) begin
                    return_state <= state; 
                    
                    if (state == U_HIJAU || state == T_HIJAU || state == S_HIJAU || state == B_HIJAU) begin
                        state <= KUNING_DARURAT;
                        counter <= 0;
                    end else begin
                        state <= DARURAT;
                        counter <= 0;
                    end
                end else begin
                    // Menjalankan counter saat di state DARURAT / KUNING_DARURAT
                    if (state != next_state) begin
                        counter <= 0;
                        state <= next_state;
                    end else begin
                        counter <= counter + 1;
                        state <= next_state;
                    end
                end
                
            // 2. PERBAIKAN LOGIKA NORMAL (JIKA TIDAK ADA AMBULANS)
            end else begin
                if (state != next_state) begin
                    counter <= 0;
                    state <= next_state;
                end else begin
                    counter <= counter + 1;
                    state <= next_state;
                end
            end
        end
    end

    // Blok Kombinasional: Logika perpindahan (Next State Logic)
    always @(*) begin
        next_state = state; 
        
        case (state)
            U_HIJAU:  if (counter >= DURASI_HIJAU || sensor_sepi[0]) next_state = U_KUNING;
            U_KUNING: if (counter >= DURASI_KUNING) next_state = T_HIJAU;

            T_HIJAU:  if (counter >= DURASI_HIJAU || sensor_sepi[1]) next_state = T_KUNING;
            T_KUNING: if (counter >= DURASI_KUNING) next_state = S_HIJAU;

            S_HIJAU:  if (counter >= DURASI_HIJAU || sensor_sepi[2]) next_state = S_KUNING;
            S_KUNING: if (counter >= DURASI_KUNING) next_state = B_HIJAU;

            B_HIJAU:  if (counter >= DURASI_HIJAU || sensor_sepi[3]) next_state = B_KUNING;
            B_KUNING: if (counter >= DURASI_KUNING) next_state = U_HIJAU;

            // 3. PERBAIKAN DUPLIKASI CASE
            KUNING_DARURAT: begin
                if (counter >= DURASI_KUNING) next_state = DARURAT;
            end
            
            DARURAT: begin
                if (ambulans == 4'b0000) next_state = return_state; 
            end

            default: next_state = U_HIJAU;
        endcase
    end

    always @(*) begin
        lampu_U = 3'b100; lampu_T = 3'b100; 
        lampu_S = 3'b100; lampu_B = 3'b100;
        
        case (state)
            U_HIJAU:  lampu_U = 3'b001;
            U_KUNING: lampu_U = 3'b010;
            T_HIJAU:  lampu_T = 3'b001;
            T_KUNING: lampu_T = 3'b010;
            S_HIJAU:  lampu_S = 3'b001;
            S_KUNING: lampu_S = 3'b010;
            B_HIJAU:  lampu_B = 3'b001;
            B_KUNING: lampu_B = 3'b010;
            
            KUNING_DARURAT: begin
                if (return_state == U_HIJAU) lampu_U = 3'b010;
                else if (return_state == T_HIJAU) lampu_T = 3'b010;
                else if (return_state == S_HIJAU) lampu_S = 3'b010;
                else if (return_state == B_HIJAU) lampu_B = 3'b010;
            end
            
            DARURAT: begin
                if (ambulans[0]) lampu_U = 3'b001;
                else if (ambulans[1]) lampu_T = 3'b001;
                else if (ambulans[2]) lampu_S = 3'b001;
                else if (ambulans[3]) lampu_B = 3'b001;
            end
        endcase
    end
endmodule