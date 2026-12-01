(() => {
  const lab = document.querySelector("[data-mg-lab]");
  if (!lab) return;

  const mode = lab.querySelector("[data-mg-mode]");
  const steps = lab.querySelector("[data-mg-steps]");
  const modeValue = lab.querySelector("[data-mg-mode-value]");
  const stepsValue = lab.querySelector("[data-mg-steps-value]");
  const summary = lab.querySelector("[data-mg-summary]");
  const canvas = lab.querySelector("canvas");
  const ctx = canvas.getContext("2d");
  if (!ctx) return;

  const intervals = 32;
  const xPosition = (i) => 38 + ((canvas.width - 76) * i) / intervals;
  const yPosition = (y) => canvas.height / 2 - y * 84;

  function drawTrace(values, color, stride, dash) {
    ctx.strokeStyle = color;
    ctx.fillStyle = color;
    ctx.lineWidth = 2.8;
    ctx.setLineDash(dash);
    ctx.beginPath();
    for (let i = 0; i <= intervals; i += stride) {
      const x = xPosition(i);
      const y = yPosition(values[i]);
      if (i === 0) ctx.moveTo(x, y);
      else ctx.lineTo(x, y);
    }
    ctx.stroke();
    ctx.setLineDash([]);
    for (let i = 0; i <= intervals; i += stride) {
      ctx.beginPath();
      ctx.arc(xPosition(i), yPosition(values[i]), stride === 2 ? 3.5 : 2.2, 0, 2 * Math.PI);
      ctx.fill();
    }
  }

  function render() {
    const k = Number(mode.value);
    const count = Number(steps.value);
    const theta = (k * Math.PI) / intervals;
    const factor = 1 - (2 / 3) * (1 - Math.cos(theta));
    const initial = Array.from({ length: intervals + 1 }, (_, i) =>
      i === 0 || i === intervals ? 0 : Math.sin(i * theta)
    );
    const smoothed = initial.map((y) => y * factor ** count);
    let coarsePeak = 0;
    for (let i = 0; i <= intervals; i += 2) {
      coarsePeak = Math.max(coarsePeak, Math.abs(smoothed[i]));
    }

    ctx.fillStyle = "#f4f7fa";
    ctx.fillRect(0, 0, canvas.width, canvas.height);
    ctx.strokeStyle = "#c7d3de";
    ctx.lineWidth = 1;
    for (let i = 0; i <= intervals; i += 2) {
      ctx.beginPath();
      ctx.moveTo(xPosition(i), 34);
      ctx.lineTo(xPosition(i), canvas.height - 37);
      ctx.stroke();
    }
    ctx.strokeStyle = "#8293a0";
    ctx.beginPath();
    ctx.moveTo(xPosition(0), yPosition(0));
    ctx.lineTo(xPosition(intervals), yPosition(0));
    ctx.stroke();

    drawTrace(initial, "#275c9b", 1, [2, 4]);
    drawTrace(smoothed, "#137157", 1, []);
    drawTrace(smoothed, "#b65a16", 2, [7, 4]);
    ctx.fillStyle = "#263a49";
    ctx.font = "16px sans-serif";
    ctx.fillText("0", xPosition(0), canvas.height - 14);
    ctx.fillText("x", canvas.width / 2, canvas.height - 14);
    ctx.fillText("1", xPosition(intervals), canvas.height - 14);

    modeValue.value = k;
    stepsValue.value = count;
    summary.textContent = [
      "单步乘子 " + factor.toFixed(4),
      count + " 步后振幅比 " + (Math.abs(factor) ** count).toFixed(4),
      "粗节点最大绝对值 " + coarsePeak.toFixed(4)
    ].join(" · ");
  }

  mode.addEventListener("input", render);
  steps.addEventListener("input", render);
  render();
})();
