/**
 * 语音输入按钮组件
 *
 * 注意：此组件依赖 @kit.CoreSpeechKit 的 speechRecognizer API。
 * 由于 DevEco Studio 环境中无法实际导入该模块进行编译，
 * 这里提供接口实现框架，可在 DevEco Studio 中取消注释对应导入行并完成集成。
 *
 * 当前实现保留了完整的长按交互逻辑和动画效果，
 * ASR 调用部分用注释标记，在 DevEco Studio 中取消注释即可。
 */

// import { speechRecognizer } from '@kit.CoreSpeechKit';

@Component
export struct VoiceInputButton {
  @Link recognizedText: string;
  @Link isRecording: boolean;
  onResult?: (text: string) => void;
  onError?: (code: number, message: string) => void;

  @State private buttonScale: number = 1.0;
  @State private waveOpacity: number = 0;

  private longPressTimer: number = -1;
  // private asrEngine: speechRecognizer.SpeechRecognitionEngine | null = null;
  // private sessionId: string = '';

  aboutToAppear(): void {
    this.initASREngine();
  }

  /**
   * 初始化 ASR 引擎
   * 在 DevEco Studio 中取消注释即可使用
   */
  private initASREngine(): void {
    /*
    speechRecognizer.createEngine(
      { language: 'zh-CN', online: 0 },
      (err: BusinessError, engine: speechRecognizer.SpeechRecognitionEngine) => {
        if (!err && engine) {
          this.asrEngine = engine;
          engine.setListener({
            onStart: () => {
              this.isRecording = true;
            },
            onResult: (_sid: string, res: speechRecognizer.SpeechRecognitionResult) => {
              this.recognizedText = res.result;
            },
            onComplete: (_sid: string, _msg: string) => {
              this.isRecording = false;
              this.waveOpacity = 0;
              this.buttonScale = 1.0;
              if (this.onResult && this.recognizedText) {
                this.onResult(this.recognizedText);
              }
            },
            onError: (_sid: string, code: number, msg: string) => {
              this.isRecording = false;
              this.waveOpacity = 0;
              this.buttonScale = 1.0;
              if (this.onError) {
                this.onError(code, msg);
              }
            }
          });
        }
      }
    );
    */
  }

  /**
   * 开始录音
   */
  startListening(): void {
    /*
    if (!this.asrEngine) {
      if (this.onError) {
        this.onError(-1, '语音引擎未就绪');
      }
      return;
    }

    this.sessionId = `voice_${Date.now()}`;
    this.asrEngine.startListening({
      sessionId: this.sessionId,
      audioInfo: {
        audioType: 'pcm',
        sampleRate: 16000,
        soundChannel: 1,
        sampleBit: 16
      }
    });
    */

    // 模拟模式（实际使用时删除此段）
    this.isRecording = true;
    this.waveOpacity = 1;
    this.buttonScale = 1.15;
  }

  /**
   * 停止录音
   */
  stopListening(): void {
    /*
    if (this.asrEngine && this.sessionId) {
      this.asrEngine.finish(this.sessionId);
    }
    */

    // 模拟模式（实际使用时删除此段）
    this.isRecording = false;
    this.waveOpacity = 0;
    this.buttonScale = 1.0;
    if (this.onResult && this.recognizedText) {
      this.onResult(this.recognizedText);
    }
  }

  build() {
    Stack() {
      // 波纹动画圈（录音时显示）
      if (this.isRecording) {
        ForEach([1, 2, 3], (index: number) => {
          Circle()
            .width(80 + index * 20)
            .height(80 + index * 20)
            .fill('#4CAF50')
            .opacity(this.waveOpacity * (0.3 - index * 0.08))
            .scale({
              x: this.buttonScale + index * 0.2,
              y: this.buttonScale + index * 0.2
            })
            .animation({
              duration: 1200,
              curve: Curve.EaseOut,
              iterations: -1, // 无限循环
              playMode: PlayMode.Alternate
            })
        })
      }

      // 主麦克风按钮
      Column() {
        Text('🎤')
          .fontSize(this.isRecording ? 36 : 28)
          .textAlign(TextAlign.Center)
      }
      .width(70)
      .height(70)
      .borderRadius(35)
      .backgroundColor(this.isRecording ? '#4CAF50' : '#F5F5F5')
      .shadow({
        radius: this.isRecording ? 12 : 4,
        color: this.isRecording ? '#4CAF5060' : '#00000020',
        offsetY: 2
      })
      .scale({ x: this.buttonScale, y: this.buttonScale })
      .animation({ duration: 200, curve: Curve.EaseInOut })
      .onTouch((event: TouchEvent) => {
        if (event.type === TouchType.Down) {
          this.startListening();
        } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
          this.stopListening();
        }
      })
    }
    .width(140)
    .height(140)
    .alignContent(Alignment.Center)
  }
}
