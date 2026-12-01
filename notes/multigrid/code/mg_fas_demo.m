function result = mg_fas_demo(J)
% 一维非线性 FAS：-u'' + u^3 = f，边界为零，粗层重新离散。
% 调用：result = mg_fas_demo(7);
if nargin == 0
    J = 7;
end
validateattributes(J, {'numeric'}, {'scalar', 'real', 'integer', '>=', 2});

n = 2^J - 1;
h = 1 / (n + 1);
x = (1:n)' * h;
uStar = sin(pi*x) + 0.1*sin(9*pi*x);
b = apply_operator(uStar, h);  % 制造离散右端，直接检查代数误差
u = zeros(n, 1);
history = zeros(41, 1);
history(1) = 1;
for k = 1:40
    u = fas(u, b, h);
    history(k + 1) = norm(b - apply_operator(u, h)) / norm(b);
    if history(k + 1) <= 1e-10
        break
    end
end
result = struct('cycles', k, 'history', history(1:k+1), ...
    'relativeResidual', history(k+1), 'maxError', norm(u-uStar, inf), ...
    'fixedPointDefect', norm(fas(uStar,b,h)-uStar, inf));
fprintf('FAS n=%d, cycles=%d, relative residual %.3e, max error %.3e\n', ...
    n, k, result.relativeResidual, result.maxError);
end

function u = fas(u, b, h)
n = numel(u);
if n == 1
    u = point_root(b, 2 / h^2);
    return
end

u = sweep(u, b, h, 1:n);
r = b - apply_operator(u, h);
coarse = 2:2:n-1;
uH0 = u(coarse);                 % 解近似使用共同点注入
rH = (r(coarse-1) + 2*r(coarse) + r(coarse+1)) / 4;
bH = apply_operator(uH0, 2*h) + rH;
uH = fas(uH0, bH, 2*h);
deltaH = [0; uH-uH0; 0];
u(coarse) = u(coarse) + deltaH(2:end-1);
u(1:2:n) = u(1:2:n) + (deltaH(1:end-1) + deltaH(2:end))/2;
u = sweep(u, b, h, n:-1:1);
end

function f = apply_operator(u, h)
withBoundary = [0; u; 0];
f = (2*u - withBoundary(1:end-2) - withBoundary(3:end)) / h^2 + u.^3;
end

function u = sweep(u, b, h, order)
withBoundary = [0; u; 0];
for i = order
    c = b(i) + (withBoundary(i) + withBoundary(i+2)) / h^2;
    withBoundary(i+1) = point_root(c, 2 / h^2);
end
u = withBoundary(2:end-1);
end

function s = point_root(c, diagonal)
% 正根满足 0 <= s <= |c|/diagonal，Newton 从该上界下降。
target = abs(c);
s = target / diagonal;
for k = 1:60
    update = ((diagonal + s^2)*s - target) / (diagonal + 3*s^2);
    s = s - update;
    if abs(update) <= 4*eps(max(1, abs(s)))
        s = sign(c)*s;
        return
    end
end
error('mg_fas_demo:pointRoot', 'Newton point solve did not converge.');
end
