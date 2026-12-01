function result = mg_poisson_demo(J)
% 零 Dirichlet 二维 Poisson：Galerkin V/W 循环、FMG 与 MG-PCG。
% 调用：result = mg_poisson_demo(6); 内点数为 (2^J-1)^2。
if nargin == 0
    J = 6;
end
validateattributes(J, {'numeric'}, {'scalar', 'real', 'integer', '>=', 2});

n = 2^J - 1;
h = 1 / (n + 1);
x = (1:n)' * h;
[X, Y] = ndgrid(x, x);
uSine = sin(pi * X) .* sin(pi * Y);
uPoly = X .* (1 - X) .* Y .* (1 - Y);
uExact = uSine + uPoly;
rhs = poisson_rhs(x);
b = rhs(:);
levels = hierarchy(n);
A = levels{1}.A;
lambda11 = (8 / h^2) * sin(pi * h / 2)^2;
uDiscrete = uPoly(:) + (2 * pi^2 / lambda11) * uSine(:);

tol = 1e-10;
maxit = 2000;
[uV, resV] = repeating_cycle(levels, b, 1, tol, 50);
[uW, resW] = repeating_cycle(levels, b, 2, tol, 50);
% 用真实 PDE 右端在每个物理网格上取样，给 FMG 生成初值。
uFMG = full_multigrid(levels, 1);

applyV = @(r) cycle(levels, 1, r, zeros(size(r)), 1);
[uCG, flagCG, ~, iterCG, resCG] = pcg(A, b, tol, maxit);
[uPCG, flagPCG, ~, iterPCG, resPCG] = pcg(A, b, tol, maxit, applyV);

result = struct('n', n, 'vCycles', numel(resV) - 1, ...
    'wCycles', numel(resW) - 1, 'cgIterations', iterCG, ...
    'pcgIterations', iterPCG, 'cgFlag', flagCG, 'pcgFlag', flagPCG, ...
    'vTrueResidual', norm(b - A*uV) / norm(b), ...
    'wTrueResidual', norm(b - A*uW) / norm(b), ...
    'cgTrueResidual', norm(b - A*uCG) / norm(b), ...
    'pcgTrueResidual', norm(b - A*uPCG) / norm(b), ...
    'algebraicError', norm(uV - uDiscrete, inf), ...
    'discretizationError', norm(uDiscrete - uExact(:), inf), ...
    'fmgError', norm(uFMG - uExact(:), inf), ...
    'fmgTrueResidual', norm(b - A*uFMG) / norm(b), ...
    'histV', resV, 'histW', resW, 'histCG', resCG / norm(b), ...
    'histPCG', resPCG / norm(b), 'solution', reshape(uV, n, n));
fprintf('n=%d, V=%d, W=%d, CG=%d, MG-PCG=%d\n', n, ...
    result.vCycles, result.wCycles, iterCG, iterPCG);
fprintf('V true relative residual %.3e, discretization inf error %.3e\n', ...
    result.vTrueResidual, result.discretizationError);
end

function levels = hierarchy(n)
h = 1 / (n + 1);
one = ones(n, 1);
L = spdiags([-one, 2*one, -one], -1:1, n, n) / h^2;
A = kron(speye(n), L) + kron(L, speye(n));
levels = cell(1, round(log2(n + 1)) - 1);
for k = 1:numel(levels)
    level.A = A;
    level.n = n;
    if n == 3
        level.cholA = chol(A, 'lower');
        levels{k} = level;
        break
    end
    nCoarse = (n - 1) / 2;
    coarse = (1:nCoarse)';
    % 粗点 2*j 直接复制，两侧中点各加一半。
    P1 = sparse([2*coarse-1; 2*coarse; 2*coarse+1], ...
        [coarse; coarse; coarse], ...
        [0.5*ones(nCoarse,1); ones(nCoarse,1); 0.5*ones(nCoarse,1)], n, nCoarse);
    level.P = kron(P1, P1);
    level.R = level.P' / 4;
    diagonal = full(diag(A));
    rowBound = max(full(sum(abs(A), 2)) ./ diagonal);
    omega = min(2/3, 4/(3*rowBound));
    level.step = omega ./ diagonal;
    levels{k} = level;
    A = level.R * (A * level.P);
    n = nCoarse;
end
end

function u = cycle(levels, k, b, u, visits)
level = levels{k};
if k == numel(levels)
    u = level.cholA' \ (level.cholA \ b);
    return
end
u = u + level.step .* (b - level.A*u);   % 前光滑
coarseRhs = level.R * (b - level.A*u);    % 限制残差
correction = zeros(size(coarseRhs));
for visit = 1:visits
    correction = cycle(levels, k + 1, coarseRhs, correction, visits);
end
u = u + level.P * correction;           % 延拓误差
u = u + level.step .* (b - level.A*u);   % 后光滑
end

function u = full_multigrid(levels, k)
level = levels{k};
x = (1:level.n)' / (level.n + 1);
f = poisson_rhs(x);
if k == numel(levels)
    u = zeros(numel(f),1);
else
    u = level.P * full_multigrid(levels, k + 1);
end
u = cycle(levels, k, f(:), u, 1);
end

function f = poisson_rhs(x)
[X, Y] = ndgrid(x, x);
f = 2 * pi^2 * sin(pi * X) .* sin(pi * Y) ...
    + 2 * (X .* (1 - X) + Y .* (1 - Y));
end

function [u, history] = repeating_cycle(levels, b, visits, tol, maxCycles)
u = zeros(size(b));
normB = norm(b);
history = zeros(maxCycles + 1,1);
history(1) = 1;
for k = 1:maxCycles
    u = cycle(levels, 1, b, u, visits);
    history(k + 1) = norm(b - levels{1}.A*u) / normB;
    if history(k + 1) <= tol
        break
    end
end
history = history(1:k+1);
end
