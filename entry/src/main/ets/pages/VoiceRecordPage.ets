import { router } from '@kit.ArkUI';
import { VoiceInputButton } from '../components/VoiceInputButton';
import { VoiceParserService, ParsedRecord } from '../service/VoiceParserService';
import { CategoryDao } from '../database/CategoryDao';
import { RecordService } from '../service/RecordService';
import { RecordType } from '../model/RecordType';
import { promptAction } from '@kit.ArkUI';
import { abilityAccessCtrl, Permissions } from '@kit.AbilityKit';

/**
 * 语音记账页
 * 长按录音 → 自动识别 → 解析文本 → 确认保存
 */
@Entry
@Component
struct VoiceRecordPage {
  @State recognizedText: string = '';
  @State isRecording: boolean = false;
  @State parsedRecord: ParsedRecord | null = null;
  @State phase: number = 0; // 0=待录音, 1=录音中, 2=识别完成/解析中, 3=显示结果
  @State isSaving: boolean = false;
  @State categoryMatchName: string = '';
  @State matchedCategoryId: number = 0;
  @State hasPermission: boolean = false;

  async aboutToAppear(): Promise<void> {
    await this.checkPermission();
  }

  /**
   * 检查麦克风权限
   */
  private async checkPermission(): Promise<void> {
    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const grantStatus = await atManager.checkAccessToken(
        getContext().applicationInfo.accessTokenId,
        'ohos.permission.MICROPHONE'
      );
      this.hasPermission = grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;

      if (!this.hasPermission) {
        await this.requestPermission();
      }
    } catch (err) {
      console.error('checkPermission error:', JSON.stringify(err));
    }
  }

  /**
   * 申请麦克风权限
   */
  private async requestPermission(): Promise<void> {
    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const result = await atManager.requestPermissionsFromUser(
        getContext(),
        ['ohos.permission.MICROPHONE']
      );
      this.hasPermission = result.authResults[0] === 0; // 0 = PERMISSION_GRANTED
    } catch (err) {
      console.error('requestPermission error:', JSON.stringify(err));
    }
  }

  /**
   * 语音识别完成回调
   */
  private onVoiceResult(text: string): void {
    this.recognizedText = text;
    this.phase = 2;
    this.parseText(text);
  }

  /**
   * 语音识别错误回调
   */
  private onVoiceError(code: number, message: string): void {
    promptAction.showToast({
      message: `识别失败: ${message || '未知错误'}`,
      duration: 2000
    });
    this.phase = 0;
  }

  /**
   * 解析语音文本
   */
  private async parseText(text: string): Promise<void> {
    try {
      const result = VoiceParserService.parse(text);
      this.parsedRecord = result;

      // 尝试从数据库匹配分类
      if (result.categoryName) {
        const categories = await CategoryDao.getAll();
        const matched = categories.find(c => c.name === result.categoryName);
        if (matched) {
          this.categoryMatchName = matched.name;
          this.matchedCategoryId = matched.id;
        }
      }

      this.phase = 3;
    } catch (err) {
      console.error('parseText error:', JSON.stringify(err));
      this.phase = 3;
    }
  }

  /**
   * 确认并保存记录
   */
  private async handleSave(): Promise<void> {
    const record = this.parsedRecord;
    if (!record || !record.amount || record.amount <= 0) {
      promptAction.showToast({ message: '未识别到有效金额', duration: 2000 });
      return;
    }

    if (this.matchedCategoryId <= 0) {
      promptAction.showToast({ message: '未识别到有效分类', duration: 2000 });
      return;
    }

    this.isSaving = true;
    try {
      await RecordService.addRecord(
        record.amount,
        record.type ?? RecordType.EXPENSE,
        this.matchedCategoryId,
        record.date ?? Date.now(),
        record.note
      );

      AppStorage.setOrCreate('recordsNeedRefresh', Date.now());
      promptAction.showToast({ message: '语音记账成功！', duration: 1500 });
      router.back();
    } catch (err) {
      const error = err as Error;
      promptAction.showToast({ message: error.message || '保存失败', duration: 2000 });
    } finally {
      this.isSaving = false;
    }
  }

  /**
   * 重置状态，重新录音
   */
  private reset(): void {
    this.phase = 0;
    this.recognizedText = '';
    this.parsedRecord = null;
    this.categoryMatchName = '';
    this.matchedCategoryId = 0;
  }

  build() {
    Column() {
      // 顶部栏
      Row() {
        Text('取消')
          .fontSize(16)
          .fontColor('#666666')
          .onClick(() => router.back())

        Text('语音记账')
          .fontSize(17)
          .fontWeight(600)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        // 占位，保持标题居中
        Text('取消')
          .fontSize(16)
          .fontColor(Color.Transparent)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
      .backgroundColor(Color.White)

      // 如果没有权限
      if (!this.hasPermission) {
        Column() {
          Text('🔒')
            .fontSize(64)
            .margin({ bottom: 16 })
          Text('需要麦克风权限才能使用语音功能')
            .fontSize(16)
            .fontColor('#666666')
            .textAlign(TextAlign.Center)
            .margin({ bottom: 24 })
          Button('授予权限')
            .fontSize(15)
            .fontColor(Color.White)
            .backgroundColor('#4CAF50')
            .borderRadius(20)
            .height(40)
            .width(140)
            .onClick(() => this.requestPermission())
        }
        .width('100%')
        .height('80%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      }
      // 主内容
      else {
        Column() {
          // 状态提示
          Text(
            this.phase === 0 ? '长按麦克风开始说话' :
            this.phase === 1 ? '正在聆听...' :
            this.phase === 2 ? '正在解析...' :
            '识别完成'
          )
            .fontSize(16)
            .fontColor('#666666')
            .margin({ top: 24, bottom: 16 })

          // 识别的文本
          if (this.recognizedText) {
            Text(this.recognizedText)
              .fontSize(20)
              .fontWeight(500)
              .fontColor('#333333')
              .textAlign(TextAlign.Center)
              .maxLines(3)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .padding({ left: 32, right: 32 })
              .margin({ bottom: 20 })
          }

          // 解析结果（阶段3显示）
          if (this.phase === 3 && this.parsedRecord) {
            this.parseResultCard()
          }

          // 麦克风按钮
          if (this.phase === 0) {
            VoiceInputButton({
              recognizedText: $recognizedText,
              isRecording: $isRecording,
              onResult: (text: string) => this.onVoiceResult(text),
              onError: (code: number, msg: string) => this.onVoiceError(code, msg)
            })
            .margin({ top: 20 })
          }

          // 阶段3：操作按钮
          if (this.phase === 3) {
            Row() {
              Button('重新说')
                .fontSize(15)
                .fontColor('#666666')
                .backgroundColor('#F5F5F5')
                .borderRadius(20)
                .height(40)
                .layoutWeight(1)
                .onClick(() => this.reset())

              Button('确认记账')
                .fontSize(15)
                .fontColor(Color.White)
                .backgroundColor(this.isSaving ? '#A5D6A7' : '#4CAF50')
                .borderRadius(20)
                .height(40)
                .layoutWeight(1)
                .margin({ left: 16 })
                .onClick(() => {
                  if (!this.isSaving) this.handleSave();
                })
            }
            .width('80%')
            .margin({ top: 20 })
          }
        }
        .width('100%')
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center)

        // 提示
        Text('例如："今天吃饭花了50块"、"工资收入8000"')
          .fontSize(12)
          .fontColor('#CCCCCC')
          .textAlign(TextAlign.Center)
          .margin({ bottom: 20 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  parseResultCard() {
    Column() {
      Text('解析结果')
        .fontSize(14)
        .fontColor('#999999')
        .margin({ bottom: 12 })

      Row() {
        Text('金额')
          .fontSize(14)
          .fontColor('#666666')
        Blank()
        Text(this.parsedRecord?.amount ? `¥${this.parsedRecord.amount.toFixed(2)}` : '未识别')
          .fontSize(16)
          .fontWeight(600)
          .fontColor(this.parsedRecord?.amount ? '#333333' : '#CCCCCC')
      }
      .width('100%')
      .padding({ top: 8, bottom: 8 })

      Divider().color('#F0F0F0')

      Row() {
        Text('类型')
          .fontSize(14)
          .fontColor('#666666')
        Blank()
        Text(
          this.parsedRecord?.type === RecordType.INCOME ? '收入' :
          this.parsedRecord?.type === RecordType.EXPENSE ? '支出' : '未识别'
        )
          .fontSize(16)
          .fontColor(this.parsedRecord?.type !== null ? '#333333' : '#CCCCCC')
      }
      .width('100%')
      .padding({ top: 8, bottom: 8 })

      Divider().color('#F0F0F0')

      Row() {
        Text('分类')
          .fontSize(14)
          .fontColor('#666666')
        Blank()
        Text(this.categoryMatchName || '未识别')
          .fontSize(16)
          .fontColor(this.categoryMatchName ? '#333333' : '#CCCCCC')
      }
      .width('100%')
      .padding({ top: 8, bottom: 8 })

      if (this.parsedRecord?.date) {
        Divider().color('#F0F0F0')

        Row() {
          Text('日期')
            .fontSize(14)
            .fontColor('#666666')
          Blank()
          Text(this.formatDate(this.parsedRecord.date))
            .fontSize(16)
            .fontColor('#333333')
        }
        .width('100%')
        .padding({ top: 8, bottom: 8 })
      }
    }
    .width('85%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 8, color: '#00000010', offsetY: 2 })
  }

  private formatDate(timestamp: number): string {
    const date = new Date(timestamp);
    const y = date.getFullYear();
    const m = (date.getMonth() + 1).toString().padStart(2, '0');
    const d = date.getDate().toString().padStart(2, '0');
    return `${y}-${m}-${d}`;
  }
}
