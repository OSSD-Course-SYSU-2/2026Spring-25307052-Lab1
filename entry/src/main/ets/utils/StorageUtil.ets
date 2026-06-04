import preferences from '@ohos.data.preferences';
import { common } from '@kit.AbilityKit';

export interface HealthRecord {
  date: string;
  weight: number;
  heartRate: number;
  sleepHours: number;
  steps: number;
  systolicPressure: number;
  diastolicPressure: number;
  temperature: number;
  waterIntake: number;
  moodScore: number;
}

export interface HealthGoals {
  weightGoal: number;
  stepsGoal: number;
  sleepGoal: number;
}

export class StorageUtil {
  private static PREFERENCES_NAME: string = 'health_records';
  private static GOALS_PREFERENCES_NAME: string = 'health_goals';

  static async saveRecord(
    context: common.UIAbilityContext,
    date: string,
    record: HealthRecord
  ): Promise<void> {
    try {
      let prefs = await preferences.getPreferences(context, StorageUtil.PREFERENCES_NAME);
      let allRecords = await StorageUtil.getAllRecords(context);

      let existingIndex = allRecords.findIndex(r => r.date === date);
      if (existingIndex >= 0) {
        allRecords[existingIndex] = record;
      } else {
        allRecords.push(record);
      }

      allRecords.sort((a, b) => b.date.localeCompare(a.date));
      await prefs.put('records', JSON.stringify(allRecords));
      await prefs.flush();
    } catch (err) {
      console.error('保存记录失败: ' + JSON.stringify(err));
    }
  }

  static async getAllRecords(context: common.UIAbilityContext): Promise<HealthRecord[]> {
    try {
      let prefs = await preferences.getPreferences(context, StorageUtil.PREFERENCES_NAME);
      let recordsStr = await prefs.get('records', '[]') as string;
      let records: HealthRecord[] = JSON.parse(recordsStr);
      return records;
    } catch (err) {
      console.error('读取记录失败: ' + JSON.stringify(err));
      return [];
    }
  }

  static async getRecordByDate(
    context: common.UIAbilityContext,
    date: string
  ): Promise<HealthRecord | null> {
    let records = await StorageUtil.getAllRecords(context);
    return records.find(r => r.date === date) || null;
  }

  static async deleteRecord(
    context: common.UIAbilityContext,
    date: string
  ): Promise<void> {
    try {
      let records = await StorageUtil.getAllRecords(context);
      let newRecords = records.filter(r => r.date !== date);
      let prefs = await preferences.getPreferences(context, StorageUtil.PREFERENCES_NAME);
      await prefs.put('records', JSON.stringify(newRecords));
      await prefs.flush();
    } catch (err) {
      console.error('删除记录失败: ' + JSON.stringify(err));
    }
  }

  static async getGoals(context: common.UIAbilityContext): Promise<HealthGoals> {
    try {
      let prefs = await preferences.getPreferences(context, StorageUtil.GOALS_PREFERENCES_NAME);
      let weightGoal = await prefs.get('weight_goal', 65) as number;
      let stepsGoal = await prefs.get('steps_goal', 8000) as number;
      let sleepGoal = await prefs.get('sleep_goal', 8) as number;
      return { weightGoal, stepsGoal, sleepGoal };
    } catch (err) {
      console.error('读取目标失败: ' + JSON.stringify(err));
      return { weightGoal: 65, stepsGoal: 8000, sleepGoal: 8 };
    }
  }

  static async saveGoals(
    context: common.UIAbilityContext,
    goals: HealthGoals
  ): Promise<void> {
    try {
      let prefs = await preferences.getPreferences(context, StorageUtil.GOALS_PREFERENCES_NAME);
      await prefs.put('weight_goal', goals.weightGoal);
      await prefs.put('steps_goal', goals.stepsGoal);
      await prefs.put('sleep_goal', goals.sleepGoal);
      await prefs.flush();
    } catch (err) {
      console.error('保存目标失败: ' + JSON.stringify(err));
    }
  }
}