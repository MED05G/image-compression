% CHOOSE RANK
%
% Smallest rank k that reaches the quality target q.
%   'sum'    (default) share of the singular-value sum kept:
%            sum(s(1:k)) / sum(s) >= q
%   'energy' share of the squared singular values (Frobenius energy):
%            sum(s(1:k).^2) / sum(s.^2) >= q
% Note: 'energy' is dominated by s(1) (mean brightness); on cameraman it
% reaches 90% at k = 2, so 'sum' is used for the 60-90% targets.
%
% Parameters:
%   s         singular values, descending
%   q         quality target in (0, 1]
%   measure   'sum' (default) or 'energy'
% Returns:
%   k         rank (1 <= k <= numel(s))
%
function k = choose_rank(s, q, measure)
    if nargin < 3 || isempty(measure), measure = 'sum'; end
    if ~(isscalar(q) && q > 0 && q <= 1)
        error('imc:quality', 'choose_rank: q must be in (0, 1], for example 0.8');
    end
    s = double(s(:));
    if sum(s) == 0
        k = 1;
        return
    end
    switch measure
        case 'sum'
            c = cumsum(s) / sum(s);
        case 'energy'
            c = cumsum(s.^2) / sum(s.^2);
        otherwise
            error('choose_rank: unknown measure "%s"', measure);
    end
    k = find(c >= q - 1e-12, 1);
    if isempty(k)
        k = numel(s);
    end
end
