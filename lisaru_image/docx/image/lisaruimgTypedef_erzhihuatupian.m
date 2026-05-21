clc
clear

% 读取图片并进行预处理
img = imread('电子爱好者协会图标.jpg');   % 读取图片
i = imresize(img, [1024, 1024]);          % 调整图片大小为 1024x1024
[Height, Width] = size(i);                % 获取图片的高度和宽度

% 获取图片的文件名（不带扩展名）
[~, img_name, ~] = fileparts(which('电子爱好者协会图标.jpg'));

% 水平镜像变换
T1 = affine2d([-1 0 0; 0 1 0; Width 0 1]); % 构造水平镜像变换矩阵
i = imwarp(i, T1);                        % 对图片进行水平镜像变换

% 二值化处理
thresh = graythresh(i);                   % 自动确定二值化阈值
i2 = im2bw(i, thresh);                    % 对图片进行二值化

% 反转二值化图像
i3 = ~i2;

% 边缘检测
PicEdge6 = edge(i3, 'roberts');           % 使用 Roberts 算子进行边缘检测
PicEdge7 = edge(PicEdge6, 'roberts');     % 再次进行边缘检测以增强边缘

% 获取边缘点的坐标
[m, n] = find(PicEdge7 == 1);

% 对坐标进行缩放和变换
m = m * 4;                                % 将 y 坐标放大 4 倍
n = n * 4;                                % 将 x 坐标放大 4 倍
m = 4096 - m;                             % 对 y 坐标进行镜像变换
n = 4096 - n;                             % 对 x 坐标进行镜像变换

% 降低采样率（每隔 sample_rate 个点取一个点）
sample_rate = 30;  % 设置采样率
m = m(1:sample_rate:end);  % 降低 y 坐标的采样率
n = n(1:sample_rate:end);  % 降低 x 坐标的采样率

% 生成 C 语言格式的码表值
len = length(m);                          % 获取边缘点的数量
x_str = sprintf('%d,', n);                % 将 x 坐标转换为字符串
y_str = sprintf('%d,', m);                % 将 y 坐标转换为字符串

% 生成 C 语言格式的结构体
c_code = sprintf(['lisaruimgTypedef lisaru_img_alp_img = {\n', ...
    '    .len = %d,\n', ...
    '    .x = {\n        %s\n    },\n', ...
    '    .y = {\n        %s\n    },\n', ...
    '};\n'], len, x_str, y_str);

% 动态生成文件名
output_filename = [img_name, '_码表值.txt'];

% 将生成的 C 语言代码写入文件
fid = fopen(output_filename, 'wt');      % 打开文件
fprintf(fid, '%s', c_code);               % 写入文件
fclose(fid);                              % 关闭文件

disp(['码表值已成功生成并保存到文件：', output_filename]);