document.addEventListener('DOMContentLoaded', () => {
    // Type effect for terminal
    const outputs = document.querySelectorAll('.terminal-body p:not(.cmd)');
    outputs.forEach(p => p.style.opacity = '0');
    
    let delay = 500;
    outputs.forEach((p, index) => {
        setTimeout(() => {
            p.style.transition = 'opacity 0.2s ease-in';
            p.style.opacity = '1';
        }, delay);
        delay += index < 4 ? 200 : 400; // Type fast at first, then slow
    });

    // Live Demo Button logic
    const runDemoBtn = document.getElementById('runDemoBtn');
    if (runDemoBtn) {
        runDemoBtn.addEventListener('click', () => {
            const threadCount = document.getElementById('threadCount').value;
            const algo = document.getElementById('schedAlgo').value;
            const demoOutput = document.getElementById('demoOutput');
            
            runDemoBtn.disabled = true;
            runDemoBtn.innerText = "Simulating...";

            const algoNames = {
                'rr': 'Round Robin (Default)',
                'rr_10': 'Round Robin (10ms Quantum)',
                'rr_50': 'Round Robin (50ms Quantum)',
                'rr_100': 'Round Robin (100ms Quantum)',
                'prio': 'Priority Based',
                'fcfs': 'First-Come, First-Served (FCFS)',
                'sjf': 'Shortest Job First (SJF)',
                'mlfq': 'Multilevel Feedback Queue (MLFQ)',
                'cfs': 'Completely Fair Scheduler (CFS)'
            };
            const algoName = algoNames[algo] || algo;

            demoOutput.innerHTML = `
                <p class="cmd">$ ./bin/stress_test --threads ${threadCount} --algo ${algo}</p>
                <p class="output highlight">=== ThreadMaster Live Simulation ===</p>
                <p class="output">Initializing Thread Pool with ${algoName} scheduling...</p>
                <p class="output">Spawning ${threadCount} worker threads...</p>
            `;
            
            setTimeout(() => {
                const time = (Math.random() * 0.03 + 0.01).toFixed(3);
                demoOutput.innerHTML += `
                    <p class="output success">Execution complete!</p>
                    <p class="output success">Total Time taken: ${time}s (Optimized)</p>
                `;
                runDemoBtn.disabled = false;
                runDemoBtn.innerText = "Run Simulation";
            }, 1500);
        });
    }

    // Initialize Vanta.js 3D Background
    if (typeof VANTA !== 'undefined') {
        VANTA.NET({
            el: "#vanta-bg",
            mouseControls: true,
            touchControls: true,
            gyroControls: false,
            minHeight: 200.00,
            minWidth: 200.00,
            scale: 1.00,
            scaleMobile: 1.00,
            color: 0x7c3aed, 
            backgroundColor: 0x050505,
            points: 12.00,
            maxDistance: 20.00,
            spacing: 16.00,
            showDots: true
        });
    }
});
