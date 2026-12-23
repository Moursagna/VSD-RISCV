\m5_TLV_version 1d: tl-x.org
\m5
   
   // ============================================
   // Welcome, new visitors! Try the "Learn" menu.
   // ============================================
   
   //use(m5-1.0)   /// uncomment to use M5 macro library.
\SV
   // Macro providing required top-level module definition, random
   // stimulus support, and Verilator config.
   m5_makerchip_module   // (Expanded in Nav-TLV view.)
\TLV
   |arithmetic
      @0
         // Reset and ID-derived operands
         $reset = *reset;

         $a[6:0] = 7'd10;
         $b[3:0] = 4'd4;
         $c[6:0] = 7'd38;
         $d[5:0] = 6'd16;

         // Accept input every cycle outside reset
         $valid_in = !$reset;

      @1
         // Stage 1: First addition
         $sum1[7:0] = $a + $b;
         $valid_s1 = $valid_in && !$reset;

      @2
         // Stage 2: Second addition
         $sum2[7:0] = $sum1 + $c;
         $valid_s2 = $valid_s1 && !$reset;

      @3
         // Stage 3: Multiplication
         $y[13:0] = $sum2 * $d;
         $valid_out = $valid_s2 && !$reset;

         // Verify every valid arithmetic result
         $error = $valid_out &&
                  ($y != 14'd832);

         *failed = $error;

         // Allow sufficient simulation cycles
         // to observe steady-state operation
         *passed = (*cyc_cnt >= 20) &&
                    $valid_out && !$error;
\SV
   endmodule
