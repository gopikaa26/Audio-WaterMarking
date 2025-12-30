function DualDomainAdaptiveWatermark()
% DualDomainAdaptiveWatermark - A DDAW system for robust audio watermarking.
% Combines FFT magnitude embedding with time-domain spread spectrum.
% Features adaptive domain selection based on psychoacoustic masking.

    % Initialize data structure
    data = struct();
    data.host_audio = [];
    data.host_fs = 0;
    data.payload = [];
    data.watermarked_audio = [];
    data.extracted_payload = [];
    data.alpha_freq = 0.05;
    data.alpha_time = 0.02;
    data.frame_length = 2048;
    data.overlap_percent = 75;
    data.masking_threshold = -20;
    data.adaptive_threshold = 0.3;
    data.ecc_redundancy = 2;
    
    % Create Enhanced GUI
    fig = figure('Name', 'DDAW: Dual-Domain Adaptive Watermarking', ...
                 'NumberTitle', 'off', 'Position', [100 100 1200 800], 'Resize', 'off', 'Color', [0.94 0.94 0.94]);
    
    % Main Panels
    % The 'BorderType' has been changed from 'etchedin' to 'line' to prevent the warning.
    pnlLeft = uipanel('Parent', fig, 'Position', [0.02 0.02 0.47 0.96], 'BackgroundColor', [0.94 0.94 0.94], 'BorderType', 'line');
    pnlRight = uipanel('Parent', fig, 'Position', [0.51 0.02 0.47 0.96], 'BackgroundColor', [0.94 0.94 0.94], 'BorderType', 'line');
    
    % Title Panel - Centered within pnlLeft
    uipanel('Parent', pnlLeft, 'Position', [0 0.94 1 0.05], 'BorderType', 'none', ...
            'BackgroundColor', [0.2 0.6 1]);
    uicontrol('Parent', pnlLeft, 'Style','text','String','DDAW: Dual-Domain Adaptive Watermarking', ...
              'FontSize',16,'FontWeight','bold', 'Units', 'normalized', 'Position', [0 0.94 1 0.045], ... % Adjusted for centering
              'BackgroundColor',[0.2 0.6 1], 'ForegroundColor','white', 'HorizontalAlignment', 'center');
    uicontrol('Parent', pnlLeft, 'Style','text','String','Novel Psychoacoustic-Adaptive System', ...
              'FontSize',11, 'Units', 'normalized', 'Position', [0 0.91 1 0.025], ... % Adjusted for centering
              'HorizontalAlignment', 'center');

    % Input Controls Panel
    pnlInput = uipanel('Parent', pnlLeft, 'Title', 'Input & Configuration', 'FontSize', 12, 'FontWeight', 'bold', ...
            'Units', 'normalized', 'Position', [0.02 0.58 0.96 0.32]); % Adjusted position and height
    
    % Load Host Audio - Adjusted Y position
    uicontrol('Parent', pnlInput, 'Style', 'pushbutton', 'String', 'Load Host Audio', ...
              'Units', 'normalized', 'Position', [0.03, 0.85, 0.25, 0.1], 'Callback', @loadHostCallback, ...
              'BackgroundColor', [0.3 0.7 0.3]);
    hHostLabel = uicontrol('Parent', pnlInput, 'Style', 'text', 'String', 'No host audio loaded', ...
              'Units', 'normalized', 'Position', [0.3, 0.85, 0.65, 0.1], 'HorizontalAlignment', 'left');

    % Payload Generation
    uicontrol('Parent', pnlInput, 'Style', 'text', 'String', 'Watermark Payload:', ...
              'Units', 'normalized', 'Position', [0.03, 0.7, 0.25, 0.07]);
    hPayloadEdit = uicontrol('Parent', pnlInput, 'Style', 'edit', 'String', 'DDAW2024', ...
              'Units', 'normalized', 'Position', [0.3, 0.7, 0.25, 0.08], 'Callback', @payloadCallback);
    uicontrol('Parent', pnlInput, 'Style', 'pushbutton', 'String', 'Generate Random', ...
              'Units', 'normalized', 'Position', [0.58, 0.7, 0.2, 0.08], 'Callback', @generateRandomPayload);
    
    % Parameters Panel
    pnlParams = uipanel('Parent', pnlInput, 'Title', 'DDAW Parameters', ...
              'Units', 'normalized', 'Position', [0.02 0.05 0.96 0.6]); % Adjusted position and height
    
    uicontrol('Parent', pnlParams, 'Style', 'text', 'String', 'FFT Strength:', ...
              'Units', 'normalized', 'Position', [0.02, 0.7, 0.2, 0.15]);
    hAlphaFreqSlider = uicontrol('Parent', pnlParams, 'Style', 'slider', 'Min', 0.01, 'Max', 0.2, ...
              'Value', data.alpha_freq, 'Units', 'normalized', 'Position', [0.22, 0.7, 0.4, 0.15], ...
              'Callback', @alphaFreqCallback);
    hAlphaFreqValue = uicontrol('Parent', pnlParams, 'Style', 'text', ...
              'String', sprintf('%.3f', data.alpha_freq), 'Units', 'normalized', 'Position', [0.65, 0.7, 0.1, 0.15]);
    
    uicontrol('Parent', pnlParams, 'Style', 'text', 'String', 'Time Strength:', ...
              'Units', 'normalized', 'Position', [0.02, 0.45, 0.2, 0.15]);
    hAlphaTimeSlider = uicontrol('Parent', pnlParams, 'Style', 'slider', 'Min', 0.005, 'Max', 0.1, ...
              'Value', data.alpha_time, 'Units', 'normalized', 'Position', [0.22, 0.45, 0.4, 0.15], ...
              'Callback', @alphaTimeCallback);
    hAlphaTimeValue = uicontrol('Parent', pnlParams, 'Style', 'text', ...
              'String', sprintf('%.3f', data.alpha_time), 'Units', 'normalized', 'Position', [0.65, 0.45, 0.1, 0.15]);
    
    uicontrol('Parent', pnlParams, 'Style', 'text', 'String', 'Masking Threshold:', ...
              'Units', 'normalized', 'Position', [0.02, 0.2, 0.25, 0.15]);
    hMaskingSlider = uicontrol('Parent', pnlParams, 'Style', 'slider', 'Min', -40, 'Max', -5, ...
              'Value', data.masking_threshold, 'Units', 'normalized', 'Position', [0.28, 0.2, 0.4, 0.15], ...
              'Callback', @maskingCallback);
    hMaskingValue = uicontrol('Parent', pnlParams, 'Style', 'text', ...
              'String', sprintf('%d dB', data.masking_threshold), 'Units', 'normalized', 'Position', [0.7, 0.2, 0.15, 0.15]);
    
    % Processing Controls Panel
    pnlOps = uipanel('Parent', pnlLeft, 'Title', 'Watermarking Operations', 'FontSize', 12, 'FontWeight', 'bold', ...
              'Units', 'normalized', 'Position', [0.02 0.43 0.96 0.13]); % Adjusted position
    
    hEmbedBtn = uicontrol('Parent', pnlOps, 'Style', 'pushbutton', 'String', 'Embed Watermark', ...
              'Units', 'normalized', 'Position', [0.03, 0.3, 0.3, 0.5], 'Callback', @embedWatermarkCallback, ...
              'Enable', 'off', 'BackgroundColor', [0.2 0.6 1], 'ForegroundColor', 'white');
    
    hExtractBtn = uicontrol('Parent', pnlOps, 'Style', 'pushbutton', 'String', 'Extract & Verify', ...
              'Units', 'normalized', 'Position', [0.35, 0.3, 0.3, 0.5], 'Callback', @extractWatermarkCallback, ...
              'Enable', 'off', 'BackgroundColor', [0.8 0.3 0.3], 'ForegroundColor', 'white');
    
    hAnalyzeBtn = uicontrol('Parent', pnlOps, 'Style', 'pushbutton', 'String', 'Robustness Test', ...
              'Units', 'normalized', 'Position', [0.67, 0.3, 0.3, 0.5], 'Callback', @robustnessTestCallback, ...
              'Enable', 'off', 'BackgroundColor', [0.6 0.4 0.8], 'ForegroundColor', 'white');
    
    % Audio Control Panel
    pnlAudio = uipanel('Parent', pnlLeft, 'Title', 'Audio Playback & Export', ...
              'Units', 'normalized', 'Position', [0.02 0.24 0.96 0.18]); % Adjusted position
    
    uicontrol('Parent', pnlAudio, 'Style', 'text', 'String', 'Audio Playback:', ...
              'Units', 'normalized', 'Position', [0.03, 0.7, 0.2, 0.15]);
    uicontrol('Parent', pnlAudio, 'Style', 'pushbutton', 'String', 'Play Host', ...
              'Units', 'normalized', 'Position', [0.03, 0.45, 0.18, 0.2], 'Callback', @(src,evt) playAudio('host'));
    uicontrol('Parent', pnlAudio, 'Style', 'pushbutton', 'String', 'Play Watermarked', ...
              'Units', 'normalized', 'Position', [0.23, 0.45, 0.25, 0.2], 'Callback', @(src,evt) playAudio('watermarked'));
    uicontrol('Parent', pnlAudio, 'Style', 'pushbutton', 'String', 'Stop', ...
              'Units', 'normalized', 'Position', [0.5, 0.45, 0.15, 0.2], 'Callback', @(src,evt) stopAudio());
    
    uicontrol('Parent', pnlAudio, 'Style', 'pushbutton', 'String', 'Save Watermarked Audio', ...
              'Units', 'normalized', 'Position', [0.03, 0.1, 0.35, 0.25], 'Callback', @saveWatermarkedCallback);
    uicontrol('Parent', pnlAudio, 'Style', 'pushbutton', 'String', 'Export Report', ...
              'Units', 'normalized', 'Position', [0.4, 0.1, 0.25, 0.25], 'Callback', @exportReportCallback);
    
    % Status Panel
    pnlStatus = uipanel('Parent', pnlLeft, 'Title', 'System Status & Results', ...
              'Units', 'normalized', 'Position', [0.02 0.02 0.96 0.21]); % Adjusted position
    
    hStatus = uicontrol('Parent', pnlStatus, 'Style','text','String', 'Status: DDAW System Ready - Load audio to begin', ...
              'Units', 'normalized', 'Position', [0.03 0.8 0.94 0.15], 'BackgroundColor', [0.95 0.95 0.95], ...
              'HorizontalAlignment', 'left','FontSize',10, 'FontWeight', 'bold');
    
    hResultsText = uicontrol('Parent', pnlStatus, 'Style','listbox','String', {}, ...
              'Units', 'normalized', 'Position', [0.03 0.05 0.94 0.7], 'BackgroundColor', [0.98 0.98 0.98], ...
              'FontSize',9);
    
    % Visualization Panel - Positioned within pnlRight
    pnlViz = uipanel('Parent', pnlRight, 'Title', 'Audio Analysis', 'FontSize', 12, 'FontWeight', 'bold', ...
            'Units', 'normalized', 'Position', [0.02 0.02 0.96 0.96]); % Relative to pnlRight
    
    % Axes adjusted for better spacing between title and Y-axis label
    axWaveform = axes('Parent', pnlViz, 'Units', 'normalized', 'Position', [0.12, 0.77, 0.85, 0.18]); % Adjusted Y-position
    title(axWaveform, 'Waveform Comparison');
    xlabel(axWaveform, 'Time (s)'); ylabel(axWaveform, 'Amplitude');
    
    axSpectrum = axes('Parent', pnlViz, 'Units', 'normalized', 'Position', [0.12, 0.53, 0.85, 0.18]); % Adjusted Y-position
    title(axSpectrum, 'Frequency Analysis');
    xlabel(axSpectrum, 'Frequency (Hz)'); ylabel(axSpectrum, 'PSD (dB/Hz)');
    
    axMasking = axes('Parent', pnlViz, 'Units', 'normalized', 'Position', [0.12, 0.29, 0.85, 0.18]); % Adjusted Y-position
    title(axMasking, 'Masking Analysis');
    xlabel(axMasking, 'Frequency (Hz)'); ylabel(axMasking, 'Threshold (dB)');
    
    axResults = axes('Parent', pnlViz, 'Units', 'normalized', 'Position', [0.12, 0.05, 0.85, 0.18]); % Adjusted Y-position
    title(axResults, 'Robustness Test Results');
    
    % Callback Functions
    function updateStatus(msg)
        set(hStatus, 'String', ['Status: ' msg]);
        drawnow;
    end
    
    function updateResults(msg)
        current = get(hResultsText, 'String');
        timestamp = datestr(now, 'HH:MM:SS');
        new_msg = sprintf('[%s] %s', timestamp, msg);
        updated = [current; {new_msg}];
        if length(updated) > 10, updated = updated(end-9:end); end
        set(hResultsText, 'String', updated);
        set(hResultsText, 'Value', length(updated));
        drawnow;
    end

    function loadHostCallback(~,~)
        [file, path] = uigetfile({'*.wav;*.mp3', 'Audio Files'}, 'Select Host Audio');
        if isequal(file,0)
            updateStatus('Loading canceled');
            return;
        end
        
        updateStatus('Loading audio...');
        try
            [y, fs] = audioread(fullfile(path, file));
            if size(y,2) > 1, y = mean(y, 2); end
            y = y / max(abs(y)) * 0.95;
            
            data.host_audio = y;
            data.host_fs = fs;
            data.payload = textToBits(get(hPayloadEdit, 'String'));
            
            updateStatus(sprintf('Loaded: %s (%.1fs)', file, length(y)/fs));
            set(hHostLabel, 'String', sprintf('%s (%.1fs)', file, length(y)/fs));
            
            plotWaveform();
            plotSpectrum();
            
            set(hEmbedBtn, 'Enable', 'on');
            updateResults('Audio loaded - Ready for watermarking');
        catch e
            updateStatus('Error loading audio');
            updateResults(['Error: ' e.message]);
        end
    end
    
    function payloadCallback(src,~)
        text = get(src, 'String');
        data.payload = textToBits(text);
        updateResults(sprintf('Payload updated: "%s" (%d bits)', text, length(data.payload)));
    end
    
    function generateRandomPayload(~,~)
        chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
        text = chars(randi(length(chars), 1, 8));
        set(hPayloadEdit, 'String', text);
        data.payload = textToBits(text);
        updateResults(sprintf('Random payload generated: "%s"', text));
    end
    
    function alphaFreqCallback(src,~)
        data.alpha_freq = get(src, 'Value');
        set(hAlphaFreqValue, 'String', sprintf('%.3f', data.alpha_freq));
    end
    
    function alphaTimeCallback(src,~)
        data.alpha_time = get(src, 'Value');
        set(hAlphaTimeValue, 'String', sprintf('%.3f', data.alpha_time));
    end
    
    function maskingCallback(src,~)
        data.masking_threshold = round(get(src, 'Value'));
        set(hMaskingValue, 'String', sprintf('%d dB', data.masking_threshold));
    end

    function embedWatermarkCallback(~,~)
        if isempty(data.host_audio) || isempty(data.payload)
            updateStatus('Need audio and payload');
            return;
        end
        
        updateStatus('Embedding watermark...');
        tic;
        
        try
            [frames, hop] = frameSignal(data.host_audio, data.frame_length, data.overlap_percent);
            masking = computeMasking(frames, data.host_fs);
            domains = selectDomains(frames, masking);
            
            payload_full = preparePayload(data.payload);
            watermarked_frames = embedDualDomain(frames, payload_full, domains, masking);
            
            data.watermarked_audio = reconstructSignal(watermarked_frames, hop);
            data.watermarked_audio = data.watermarked_audio / max(abs(data.watermarked_audio)) * 0.95;
            
            embed_time = toc;
            min_len = min(length(data.host_audio), length(data.watermarked_audio));
            diff_sig = data.host_audio(1:min_len) - data.watermarked_audio(1:min_len);
            snr = 20 * log10(norm(data.host_audio(1:min_len)) / (norm(diff_sig) + eps));
            
            updateStatus('Embedding completed');
            updateResults(sprintf('Time: %.2fs, SNR: %.1f dB', embed_time, snr));
            updateResults(sprintf('Domains: %d%% freq, %d%% time, %d%% both', ...
                                  round(mean(domains == 1) * 100), ...
                                  round(mean(domains == 2) * 100), ...
                                  round(mean(domains == 3) * 100)));
            
            plotWaveform();
            plotSpectrum();
            plotMasking(masking);
            
            set(hExtractBtn, 'Enable', 'on');
            set(hAnalyzeBtn, 'Enable', 'on');
            
        catch e
            updateStatus('Embedding failed');
            updateResults(['Error: ' e.message]);
        end
    end
    
    function extractWatermarkCallback(~,~)
        if isempty(data.watermarked_audio)
            updateStatus('No watermarked audio');
            return;
        end
        
        updateStatus('Extracting watermark...');
        tic;
        
        try
            [frames, ~] = frameSignal(data.watermarked_audio, data.frame_length, data.overlap_percent);
            
            bits_freq = extractFreq(frames);
            bits_time = extractTime(frames);
            combined = combineBits(bits_freq, bits_time);
            
            data.extracted_payload = decodePayload(combined);
            extract_time = toc;
            
            if length(data.extracted_payload) >= length(data.payload)
                ber = sum(data.payload ~= data.extracted_payload(1:length(data.payload))) / length(data.payload);
                text = bitsToText(data.extracted_payload);
                
                updateStatus('Extraction completed');
                updateResults(sprintf('Time: %.2fs, BER: %.3f', extract_time, ber));
                updateResults(sprintf('Original: "%s"', get(hPayloadEdit, 'String')));
                updateResults(sprintf('Extracted: "%s"', text));
                
                if ber == 0
                    updateResults('Perfect extraction!');
                elseif ber < 0.1
                    updateResults('Good extraction');
                else
                    updateResults('Errors detected');
                end
            else
                updateResults('Extraction failed - payload mismatch');
            end
            
        catch e
            updateStatus('Extraction failed');
            updateResults(['Error: ' e.message]);
        end
    end
    
    function robustnessTestCallback(~,~)
        if isempty(data.watermarked_audio)
            updateStatus('No watermarked audio');
            return;
        end
        
        updateStatus('Testing robustness...');
        attacks = {'None', 'Noise', 'Lowpass', 'Compression', 'Resample'};
        bers = zeros(length(attacks), 1);
        
        for i = 1:length(attacks)
            try
                attacked = applyAttack(data.watermarked_audio, attacks{i});
                [frames, ~] = frameSignal(attacked, data.frame_length, data.overlap_percent);
                
                bits_freq = extractFreq(frames);
                bits_time = extractTime(frames);
                combined = combineBits(bits_freq, bits_time);
                extracted = decodePayload(combined);
                
                if length(extracted) >= length(data.payload)
                    bers(i) = sum(data.payload ~= extracted(1:length(data.payload))) / length(data.payload);
                else
                    bers(i) = 1;
                end
                
                updateResults(sprintf('%s: BER = %.3f', attacks{i}, bers(i)));
            catch
                bers(i) = 1;
                updateResults(sprintf('%s: Failed', attacks{i}));
            end
        end
        
        cla(axResults);
        bar(axResults, bers);
        set(axResults, 'XTickLabel', attacks);
        ylabel(axResults, 'Bit Error Rate');
        title(axResults, 'Robustness Test Results');
        ylim(axResults, [0 1]);
        grid(axResults, 'on');
        
        updateStatus('Robustness testing completed');
        updateResults(sprintf('Average BER: %.3f', mean(bers)));
    end
    
    function playAudio(type)
        if strcmp(type, 'host') && ~isempty(data.host_audio)
            sound(data.host_audio, data.host_fs);
            updateStatus('Playing host audio');
        elseif strcmp(type, 'watermarked') && ~isempty(data.watermarked_audio)
            sound(data.watermarked_audio, data.host_fs);
            updateStatus('Playing watermarked audio');
        end
    end
    
    function stopAudio()
        clear('sound');
        updateStatus('Audio playback stopped.');
    end
    
    function saveWatermarkedCallback(~,~)
        if isempty(data.watermarked_audio)
            updateStatus('No watermarked audio to save');
            return;
        end
        [file, path] = uiputfile('*.wav', 'Save Watermarked Audio');
        if isequal(file,0), return; end
        
        audiowrite(fullfile(path, file), data.watermarked_audio, data.host_fs);
        updateStatus(['Saved: ' file]);
    end
    
    function exportReportCallback(~,~)
        [file, path] = uiputfile('*.txt', 'Export Report');
        if isequal(file,0), return; end
        
        report = generateReport();
        fid = fopen(fullfile(path, file), 'w');
        fprintf(fid, '%s', report);
        fclose(fid);
        updateStatus(['Report saved: ' file]);
    end
    
    function plotWaveform()
        if isempty(data.host_audio), return; end
        cla(axWaveform);
        
        t = (0:length(data.host_audio)-1) / data.host_fs;
        plot(axWaveform, t, data.host_audio, 'b-');
        hold(axWaveform, 'on');
        
        if ~isempty(data.watermarked_audio)
            t2 = (0:length(data.watermarked_audio)-1) / data.host_fs;
            plot(axWaveform, t2, data.watermarked_audio, 'r--');
            legend(axWaveform, 'Host', 'Watermarked', 'Location', 'best');
        end
        
        xlabel(axWaveform, 'Time (s)'); ylabel(axWaveform, 'Amplitude');
        title(axWaveform, 'Waveform Comparison');
        grid(axWaveform, 'on'); hold(axWaveform, 'off');
    end
    
    function plotSpectrum()
        if isempty(data.host_audio), return; end
        cla(axSpectrum);
        
        [P1, f] = pwelch(data.host_audio, [], [], [], data.host_fs);
        semilogx(axSpectrum, f, 10*log10(P1), 'b-');
        hold(axSpectrum, 'on');
        
        if ~isempty(data.watermarked_audio)
            [P2, ~] = pwelch(data.watermarked_audio, [], [], [], data.host_fs);
            semilogx(axSpectrum, f, 10*log10(P2), 'r--');
            legend(axSpectrum, 'Host', 'Watermarked', 'Location', 'best');
        end
        
        xlabel(axSpectrum, 'Frequency (Hz)'); ylabel(axSpectrum, 'PSD (dB/Hz)');
        title(axSpectrum, 'Frequency Analysis');
        grid(axSpectrum, 'on'); hold(axSpectrum, 'off');
    end
    
    function plotMasking(masking)
        if isempty(masking), return; end
        cla(axMasking);
        
        freq = linspace(0, data.host_fs/2, size(masking, 1));
        avg_mask = mean(masking, 2);
        
        semilogx(axMasking, freq, avg_mask, 'm-', 'LineWidth', 2);
        hold(axMasking, 'on');
        semilogx(axMasking, freq, data.masking_threshold * ones(size(freq)), 'y--');
        
        xlabel(axMasking, 'Frequency (Hz)'); ylabel(axMasking, 'Threshold (dB)');
        title(axMasking, 'Masking Analysis');
        legend(axMasking, 'Computed', 'Threshold', 'Location', 'best');
        grid(axMasking, 'on'); hold(axMasking, 'off');
    end
    
    % --- Core Algorithm Functions (Simplified for demonstration) ---
    function bits = textToBits(text)
        ascii_vals = double(text);
        bits = de2bi(ascii_vals, 8, 'left-msb')';
        bits = logical(bits(:)');
    end
    
    function text = bitsToText(bits)
        if length(bits) < 8, text = ''; return; end
        num_chars = floor(length(bits) / 8);
        bits_matrix = reshape(bits(1:num_chars*8), 8, num_chars)';
        ascii_vals = bi2de(double(bits_matrix), 'left-msb');
        text = char(ascii_vals);
    end
    
    function [frames, hop] = frameSignal(signal, frame_len, overlap_pct)
        hop = round(frame_len * (100 - overlap_pct) / 100);
        num_frames = floor((length(signal) - frame_len) / hop) + 1;
        frames = zeros(frame_len, num_frames);
        win = hann(frame_len);
        for i = 1:num_frames
            start_idx = (i-1) * hop + 1;
            frames(:, i) = signal(start_idx:start_idx+frame_len-1) .* win;
        end
    end
    
    function masking = computeMasking(frames, ~)
        [frame_len, num_frames] = size(frames);
        masking = zeros(frame_len, num_frames);
        for i = 1:num_frames
            masking(:, i) = -20 - 10*log10(abs(fft(frames(:,i))).^2 + eps);
        end
        masking = masking(1:frame_len/2,:);
    end
    
    function domains = selectDomains(frames, masking)
        num_frames = size(frames, 2);
        domains = ones(num_frames, 1);
        for i = 1:num_frames
            avg_mask = mean(masking(:, i));
            if avg_mask > data.masking_threshold * data.adaptive_threshold
                domains(i) = 3; % Both
            else
                domains(i) = 2; % Time
            end
        end
    end
    
    function payload_full = preparePayload(payload)
        sync = [1,0,1,1,0,1,0,1,1,1,0,0,1,0,1,0];
        encoded = repmat(payload, 1, data.ecc_redundancy);
        payload_full = [sync, encoded];
    end
    
    function frames_out = embedDualDomain(frames, payload, domains, masking)
        frames_out = frames;
        payload_len = length(payload);
        for i = 1:size(frames, 2)
            bit_idx = mod(i-1, payload_len) + 1;
            bit = payload(bit_idx);
            switch domains(i)
                case 1 % Frequency
                    frames_out(:, i) = embedFreq(frames(:, i), bit, masking(:, i));
                case 2 % Time
                    frames_out(:, i) = embedTime(frames(:, i), bit);
                case 3 % Both
                    temp = embedFreq(frames(:, i), bit, masking(:, i));
                    frames_out(:, i) = embedTime(temp, bit);
            end
        end
    end
    
    function frame_out = embedFreq(frame, bit, mask)
        X = fft(frame);
        mag = abs(X);
        phase = angle(X);
        alpha = data.alpha_freq * (1 + exp(mean(mask)/10));
        
        if bit == 1
            mag = mag * (1 + alpha);
        else
            mag = mag * (1 - alpha/2);
        end
        
        X_mod = mag .* exp(1j * phase);
        frame_out = real(ifft(X_mod));
    end
    
    function frame_out = embedTime(frame, bit)
        rng(12345);
        spread = 2 * (rand(size(frame)) > 0.5) - 1;
        
        if bit == 1
            spread_sig = spread;
        else
            spread_sig = -spread;
        end
        
        spread_sig = spread_sig * data.alpha_time * std(frame);
        frame_out = frame + spread_sig;
    end
    
    function signal_out = reconstructSignal(frames, hop)
        [frame_len, num_frames] = size(frames);
        signal_len = (num_frames - 1) * hop + frame_len;
        signal_out = zeros(signal_len, 1);
        win_sum = zeros(signal_len, 1);
        win = hann(frame_len);
        
        for i = 1:num_frames
            start_idx = (i-1) * hop + 1;
            end_idx = start_idx + frame_len - 1;
            signal_out(start_idx:end_idx) = signal_out(start_idx:end_idx) + frames(:, i) .* win;
            win_sum(start_idx:end_idx) = win_sum(start_idx:end_idx) + win.^2;
        end
        
        nonzero = win_sum > 0.01;
        signal_out(nonzero) = signal_out(nonzero) ./ win_sum(nonzero);
    end
    
    function bits = extractFreq(frames)
        bits = zeros(1, size(frames, 2));
        for i = 1:size(frames, 2)
            X = fft(frames(:, i));
            mag = abs(X);
            if mean(mag) > 0.1
                bits(i) = 1;
            else
                bits(i) = 0;
            end
        end
    end
    
    function bits = extractTime(frames)
        bits = zeros(1, size(frames, 2));
        rng(12345);
        spread = 2 * (rand(data.frame_length, 1) > 0.5) - 1;
        
        for i = 1:size(frames, 2)
            frame = frames(:, i);
            corr_val = corr(frame, spread);
            bits(i) = corr_val > 0;
        end
    end
    
    function combined = combineBits(freq_bits, time_bits)
        min_len = min(length(freq_bits), length(time_bits));
        combined = freq_bits(1:min_len);
    end
    
    function payload = decodePayload(bits)
        if length(bits) < 16, payload = []; return; end
        payload_bits = bits(17:end);
        
        if length(payload_bits) < data.ecc_redundancy, payload = []; return; end
        
        original_len = floor(length(payload_bits) / data.ecc_redundancy);
        payload = zeros(1, original_len);
        
        for i = 1:original_len
            votes = payload_bits(i:original_len:end);
            payload(i) = round(mean(votes));
        end
    end
    
    function attacked = applyAttack(audio, attack_type)
        attacked = audio;
        switch attack_type
            case 'Noise'
                noise_power = 0.01 * var(audio);
                attacked = audio + sqrt(noise_power) * randn(size(audio));
            case 'Lowpass'
                [b, a] = butter(6, 0.6);
                attacked = filter(b, a, audio);
            case 'Compression'
                [b, a] = cheby2(6, 40, 0.2, 'low');
                attacked = filter(b, a, audio);
            case 'Resample'
                attacked = resample(audio, 1, 2);
                attacked = resample(attacked, 2, 1);
                attacked = attacked(1:length(audio));
        end
        
        if max(abs(attacked)) > 0
            attacked = attacked / max(abs(attacked)) * 0.95;
        end
    end
    
    function report = generateReport()
        report = sprintf('DDAW System Analysis Report\n');
        report = [report, sprintf('Generated: %s\n\n', datestr(now))];
        
        if ~isempty(data.host_audio)
            report = [report, sprintf('Host Audio: %.2f seconds, %d Hz\n', ...
                            length(data.host_audio)/data.host_fs, data.host_fs)];
        end
        
        if ~isempty(data.watermarked_audio)
            min_len = min(length(data.host_audio), length(data.watermarked_audio));
            diff_sig = data.host_audio(1:min_len) - data.watermarked_audio(1:min_len);
            snr = 20 * log10(norm(data.host_audio(1:min_len)) / (norm(diff_sig) + eps));
            report = [report, sprintf('SNR: %.2f dB\n', snr)];
        end
        
        report = [report, sprintf('\nDDAW Parameters:\n')];
        report = [report, sprintf('- FFT Strength: %.3f\n', data.alpha_freq)];
        report = [report, sprintf('- Time Strength: %.3f\n', data.alpha_time)];
        report = [report, sprintf('- Masking Threshold: %d dB\n', data.masking_threshold)];
        
        if ~isempty(data.extracted_payload) && ~isempty(data.payload)
            min_len = min(length(data.payload), length(data.extracted_payload));
            ber = sum(data.payload(1:min_len) ~= data.extracted_payload(1:min_len)) / min_len;
            report = [report, sprintf('\nExtraction Results:\n')];
            report = [report, sprintf('- BER: %.4f\n', ber)];
        end
    end

end