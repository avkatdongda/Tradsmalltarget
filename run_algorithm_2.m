function saliency_maps = run_algorithm_2(img_list, algo_name)
    num_imgs = length(img_list);
    saliency_maps = cell(num_imgs, 1);
    
    fprintf('>>> 开始运行算法: %s (共 %d 帧)\n', algo_name, num_imgs);
    
    % 设定播报频率：大约每完成 5% 播报一次，最少每 10 帧播报一次
    report_step = max(1, floor(num_imgs / 20)); 
    
    t_start = tic; % 启动计时器
    
    for i = 1:num_imgs
        img = img_list{i};
        
        % 根据传入的算法名称调用对应函数
        switch algo_name
            case 'WSLCM'
                out_map = WSLCM_fun(img);
            case 'TLLCM'
                out_map = TLLCM_fun(img);
            case 'RLCM'
                out_map = RLCM(img);
            case 'MLCM'
                out_map = MLCM_fun(img);
            case 'MPCM'
                out_map = MPCM_fun(img);
            case 'BLCM'
                out_map = BLCM(img);
            case 'AdMD'
                out_map = AdMD7_eff(img);
            otherwise
                error('未知的算法名称: %s，请检查拼写！', algo_name);
        end
        
        % 归一化处理
        out_min = min(out_map(:));
        out_max = max(out_map(:));
        if out_max > out_min
            out_map = double(out_map - out_min) / double(out_max - out_min);
        else
            out_map = zeros(size(out_map));
        end
        
        saliency_maps{i} = out_map;
        
        % --- 进度与剩余时间预测播报 ---
        if mod(i, report_step) == 0 || i == num_imgs
            t_elapsed = toc(t_start); % 已经消耗的时间
            t_per_frame = t_elapsed / i; % 平均每帧耗时
            t_remaining = t_per_frame * (num_imgs - i); % 预计剩余时间
            
            fprintf('    进度: %3d/%d (%5.1f%%) | 已用时: %6.1fs | 预计剩余: %6.1fs\n', ...
                i, num_imgs, (i/num_imgs)*100, t_elapsed, t_remaining);
        end
    end
    
    fprintf('>>> 算法 %s 运行完毕！总耗时: %.1f 秒。\n\n', algo_name, toc(t_start));
end