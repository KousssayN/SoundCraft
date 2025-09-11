% Load or Record Audio
fs = 44100; % Sampling rate
disp('Choose audio input: (1) Record, (2) Load file');
choice = input('Enter choice: ');

try
    if choice == 1
        fs = 44100; % Sampling rate
        disp('Press "Start Recording" to begin recording');
        disp('Press "Stop Recording" to stop recording');

        % Set up audio recorder
        recObj = audiorecorder(fs, 16, 1);

        % Wait for user to press "Start"
        startButton = input('Press 1 to start recording: ');

        if startButton == 1
            disp('Recording... Speak now!');
            record(recObj);

            % Wait until user decides to stop
            input('Press Enter to stop recording...');
            stop(recObj);

            disp('Recording stopped!');

            % Retrieve audio data
            audio = getaudiodata(recObj);

           

            disp('Audio data successfully loaded.');
        else
            disp('No recording started');
        end

    elseif choice == 2
        [fileName, filePath] = uigetfile({'*.wav', 'WAV Files (*.wav)'});
        if isequal(fileName, 0)
            error('No file selected.');
        end
        [audio, fs] = audioread(fullfile(filePath, fileName));
        disp(['Loaded file: ', fileName]);
    else
        error('Invalid choice! Please select 1 or 2.');
    end

    % Normalize audio
    
catch ME
    disp(['Error: ', ME.message]);
    return;
end

% Select effect
disp('Select effect: (1) Pitch Shift, (2) Speed Change, (3) Band-Pass Filter, (4) Robot Voice , (5) Reverse Audio ');
effect = input('Enter choice: ');
try
    switch effect
        case 1 % Pitch Shift
            semitones = input('Enter semitone shift (+/-): ');
            audio = pitchShift(audio, fs, semitones);
            disp('Pitch shifted successfully.');
        case 2 % Speed Change
            stretchInput = input('Enter stretch factor (0 = same, >0 = slower, <0 = faster): ');
            audio = timeStretch(audio, stretchInput);

        case 3 % Band-Pass Filter
            lowFreq = input('Enter low frequency cutoff: ');
            highFreq = input('Enter high frequency cutoff: ');
            audio = applyBandPass(audio, fs, lowFreq, highFreq);

        case 4 % Robot Voice
            audio = robotVoice(audio, fs);
            disp('Robot voice effect applied successfully.');
        case 5 %reverse audio
            audio = reverseAudio(audio);
            disp('Voice reversed succsusfully.');
        otherwise
            error('Invalid effect choice! Please select 1, 2, 3, 4, or 5.');
    end

  
catch ME
    disp(['Error: ', ME.message]);
    return;
end

% Play and visualize final processed audio
disp('Starting playback with real-time visualization...');
playbackWithVisualization(audio, fs);
disp('Playback complete.');

% Save processed audio prompt
disp('Do you want to save the processed audio? (y/n)');
saveChoice = input('Enter choice: ', 's');

try
    if strcmpi(saveChoice, 'y')
        [fileName, filePath] = uiputfile('processed_audio.wav', 'Save Processed Audio');
        if isequal(fileName, 0)
            disp('Save operation cancelled.');
        else
            audiowrite(fullfile(filePath, fileName), audio, fs);
            disp(['Processed audio saved as: ', fileName]);
        end
    else
        disp('Processed audio not saved.');
    end
catch ME
    disp(['Error saving file: ', ME.message]);
end

% Supporting Functions
function playbackWithVisualization(audio, fs)
% Normalize audio


% Visualization parameters
chunkSize = 1024;
nfft = 1024;

% Initialize visualization
figure;
h = plot(0, 0);
xlim([0 fs / 4]);
ylim([0 45]);
xlabel('Frequency (Hz)');
ylabel('Magnitude');
grid on;

% Initialize audio player
player = audioplayer(audio, fs);

% Timer for visualization updates
t = timer('TimerFcn', @(~,~) updateVisualization(audio, fs, h, chunkSize, nfft, player), ...
    'Period', 0.05, 'ExecutionMode', 'fixedRate');

try
    % Start playback
    play(player);
    start(t);

    % Wait for playback to finish
    while isplaying(player)
        pause(0.1);
    end

    % Cleanup
    stop(t);
    delete(t);
    close;
catch ME
    disp(['Error during playback: ', ME.message]);
    stop(t);
    delete(t);
end
end

function updateVisualization(audio, fs, h, chunkSize, nfft, player)
if ~isvalid(player) || ~isplaying(player)
    return;
end

% Current playback position
currentSample = player.CurrentSample;
startIdx = max(1, currentSample - chunkSize + 1);
endIdx = min(currentSample, length(audio));

% FFT analysis
chunk = audio(startIdx:endIdx);
Y = fft(chunk, nfft);
f = (0:nfft / 2 - 1) * (fs / nfft);
magnitude = abs(Y(1:nfft / 2));

% Update visualization
set(h, 'XData', f, 'YData', magnitude);
drawnow;
end


function y = pitchShift(audio, fs, semitones)
factor = 2^(semitones / 12);
newFs = fs * factor;
y = resample(audio, round(newFs), fs);
end


function y = timeStretch(audio, input)
% Handle cases for input
if input == 0
    % No change
    y = audio;
    return;
elseif input > 0
    % Stretch audio (slow down)
    factor = 1 + input;
else
    % Compress audio (speed up)
    factor = 1 / (1 + abs(input));
end

% Resample the audio
originalFs = 44100; % Assume the original sample rate is 44100 Hz
newFs = round(originalFs * factor);
y = resample(audio, newFs, originalFs);
y = y / max(abs(y)); % Normalize the result
end



function y = applyBandPass(audio, fs, lowFreq, highFreq)
[b, a] = butter(2, [lowFreq highFreq] / (fs / 2), 'bandpass');
y = filter(b, a, audio);
end


function y = robotVoice(audio, fs)
modFreq = 30;
t = (0:length(audio)-1)' / fs;
y = audio .* sign(sin(2 * pi * modFreq * t));
end

function y = reverseAudio(audio)
y = flipud(audio);
end




