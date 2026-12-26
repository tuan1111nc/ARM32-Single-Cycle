; ARM A32 subset. Byte addresses 4..32 contain 3,7,2,8,5,4,6,1.
        SUB   r0, pc, pc       ; deterministic zero using R15
        ADD   r1, r0, #0       ; cursor before first element
        ADD   r2, r0, #8       ; remaining
        AND   r3, r0, r0       ; sum
        ORR   r4, r0, #0       ; odd count
loop:   LDR   r5, [r1, #4]
        ADD   r3, r3, r5
        AND   r6, r5, #1
        ADD   r4, r4, r6
        ADD   r1, r1, #4
        SUBS  r2, r2, #1
        BNE   loop
        STRNE r5, [r0, #60]    ; must be suppressed
        ADD   r7, r0, #8
        SUB   r7, r7, r4       ; even count
        STR   r3, [r0, #64]
        STR   r4, [r0, #68]
        STR   r7, [r0, #72]
        LDR   r8, [r0, #64]    ; verify write/read
        ORR   r9, r0, #128     ; done bit
        ORR   r10, r9, r8
        B     finish
        STR   r0, [r0, #60]    ; must be skipped
finish: STR   r10, [r0, #76]
stop:   B     stop
