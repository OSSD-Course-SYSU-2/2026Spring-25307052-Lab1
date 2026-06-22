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

export interface SignInfo {
  lastSignDate: string;
  continuousDays: number;
  totalDays: number;
  signRecords: string[];
}

export interface Badge {
  id: string;
  icon: string;
  name: string;
  description: string;
  unlocked: boolean;
}

export interface UserInfo {
  username: string;
  password: string;
  nickname: string;
  createdAt: string;
}

export interface RegisterResult {
  success: boolean;
  message: string;
}

export interface LoginResult {
  success: boolean;
  message: string;
  user?: UserInfo;
}

export interface ChangePasswordResult {
  success: boolean;
  message: string;
}

export class StorageUtil {
  private static PREFERENCES_NAME: string = 'health_records';
  private static GOALS_PREFERENCES_NAME: string = 'health_goals';

  // ==================== 记录操作 ====================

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

  // ==================== 目标操作 ====================

  static async getGoals(context: common.UIAbilityContext): Promise<HealthGoals> {
    try {
      let prefs = await preferences.getPreferences(context, StorageUtil.GOALS_PREFERENCES_NAME);
      let weightGoal = await prefs.get('weight_goal', 65) as number;
      let stepsGoal = await prefs.get('steps_goal', 8000) as number;
      let sleepGoal = await prefs.get('sleep_goal', 8) as number;
      let result: HealthGoals = { weightGoal: weightGoal, stepsGoal: stepsGoal, sleepGoal: sleepGoal };
      return result;
    } catch (err) {
      console.error('读取目标失败: ' + JSON.stringify(err));
      let defaultResult: HealthGoals = { weightGoal: 65, stepsGoal: 8000, sleepGoal: 8 };
      return defaultResult;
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

  // ==================== 签到操作 ====================

  static async doSignIn(context: common.UIAbilityContext): Promise<void> {
    let today = new Date();
    let todayStr = `${today.getFullYear()}-${today.getMonth()+1}-${today.getDate()}`;

    let prefs = await preferences.getPreferences(context, 'sign_in_data');
    let signRecordsStr = await prefs.get('sign_records', '[]') as string;
    let signRecords: string[] = JSON.parse(signRecordsStr);

    if (!signRecords.includes(todayStr)) {
      signRecords.push(todayStr);
      await prefs.put('sign_records', JSON.stringify(signRecords));
      await prefs.flush();
    }
  }

  static async getSignInInfo(context: common.UIAbilityContext): Promise<SignInfo> {
    let prefs = await preferences.getPreferences(context, 'sign_in_data');
    let signRecordsStr = await prefs.get('sign_records', '[]') as string;
    let signRecords: string[] = JSON.parse(signRecordsStr);

    let totalDays = signRecords.length;
    let lastSignDate = signRecords.length > 0 ? signRecords[signRecords.length - 1] : '';

    let continuousDays = 0;
    for (let i = signRecords.length - 1; i >= 0; i--) {
      let checkDate = new Date();
      checkDate.setDate(checkDate.getDate() - (signRecords.length - 1 - i));
      let checkStr = `${checkDate.getFullYear()}-${checkDate.getMonth()+1}-${checkDate.getDate()}`;
      if (signRecords[i] === checkStr) {
        continuousDays++;
      } else {
        break;
      }
    }

    let result: SignInfo = {
      lastSignDate: lastSignDate,
      continuousDays: continuousDays,
      totalDays: totalDays,
      signRecords: signRecords
    };
    return result;
  }

  // ==================== 徽章操作 ====================

  static async getUserBadges(context: common.UIAbilityContext): Promise<Badge[]> {
    let records = await StorageUtil.getAllRecords(context);
    let signInfo = await StorageUtil.getSignInInfo(context);

    let totalDays = records.length;
    let continuousDays = signInfo.continuousDays;

    let badges: Badge[] = [];

    let badge1: Badge = {
      id: 'beginner',
      icon: '🌱',
      name: '新手入门',
      description: '记录第1天健康数据',
      unlocked: totalDays >= 1
    };
    badges.push(badge1);

    let badge2: Badge = {
      id: 'recorder',
      icon: '📝',
      name: '记录达人',
      description: '累计记录7天',
      unlocked: totalDays >= 7
    };
    badges.push(badge2);

    let badge3: Badge = {
      id: 'star',
      icon: '⭐',
      name: '健康之星',
      description: '累计记录30天',
      unlocked: totalDays >= 30
    };
    badges.push(badge3);

    let badge4: Badge = {
      id: 'master',
      icon: '👑',
      name: '健康大师',
      description: '累计记录100天',
      unlocked: totalDays >= 100
    };
    badges.push(badge4);

    let badge5: Badge = {
      id: 'fire',
      icon: '🔥',
      name: '连续签到7天',
      description: '连续签到7天',
      unlocked: continuousDays >= 7
    };
    badges.push(badge5);

    let badge6: Badge = {
      id: 'strong',
      icon: '💪',
      name: '连续签到30天',
      description: '连续签到30天',
      unlocked: continuousDays >= 30
    };
    badges.push(badge6);

    return badges;
  }

  static async getUnlockedBadgeCount(context: common.UIAbilityContext): Promise<number> {
    let badges = await StorageUtil.getUserBadges(context);
    let count: number = 0;
    for (let i = 0; i < badges.length; i++) {
      if (badges[i].unlocked) {
        count++;
      }
    }
    return count;
  }

  // ==================== 用户管理 ====================

  static async registerUser(context: common.UIAbilityContext, username: string, password: string, nickname: string): Promise<RegisterResult> {
    try {
      let users: UserInfo[] = await StorageUtil.getAllUsers(context);
      for (let i = 0; i < users.length; i++) {
        if (users[i].username === username) {
          let result: RegisterResult = { success: false, message: '用户名已存在' };
          return result;
        }
      }

      let newUser: UserInfo = {
        username: username,
        password: password,
        nickname: nickname || username,
        createdAt: new Date().toISOString()
      };

      users.push(newUser);

      let prefs = await preferences.getPreferences(context, 'user_data');
      await prefs.put('users', JSON.stringify(users));
      await prefs.flush();

      let result: RegisterResult = { success: true, message: '注册成功' };
      return result;
    } catch (err) {
      console.error('注册失败: ' + JSON.stringify(err));
      let result: RegisterResult = { success: false, message: '注册失败，请重试' };
      return result;
    }
  }

  static async loginUser(context: common.UIAbilityContext, username: string, password: string): Promise<LoginResult> {
    try {
      let users: UserInfo[] = await StorageUtil.getAllUsers(context);
      for (let i = 0; i < users.length; i++) {
        if (users[i].username === username && users[i].password === password) {
          let prefs = await preferences.getPreferences(context, 'user_data');
          await prefs.put('current_user', JSON.stringify(users[i]));
          await prefs.flush();
          let result: LoginResult = { success: true, message: '登录成功', user: users[i] };
          return result;
        }
      }
      let result: LoginResult = { success: false, message: '用户名或密码错误' };
      return result;
    } catch (err) {
      console.error('登录失败: ' + JSON.stringify(err));
      let result: LoginResult = { success: false, message: '登录失败，请重试' };
      return result;
    }
  }

  static async getCurrentUser(context: common.UIAbilityContext): Promise<UserInfo | null> {
    try {
      let prefs = await preferences.getPreferences(context, 'user_data');
      let userStr: string = await prefs.get('current_user', '') as string;
      if (userStr === '') {
        return null;
      }
      let user: UserInfo = JSON.parse(userStr);
      return user;
    } catch (err) {
      console.error('获取当前用户失败: ' + JSON.stringify(err));
      return null;
    }
  }

  static async logoutUser(context: common.UIAbilityContext): Promise<void> {
    try {
      let prefs = await preferences.getPreferences(context, 'user_data');
      await prefs.delete('current_user');
      await prefs.flush();
    } catch (err) {
      console.error('退出登录失败: ' + JSON.stringify(err));
    }
  }

  static async changePassword(context: common.UIAbilityContext, username: string, oldPassword: string, newPassword: string): Promise<ChangePasswordResult> {
    try {
      let users: UserInfo[] = await StorageUtil.getAllUsers(context);
      for (let i = 0; i < users.length; i++) {
        if (users[i].username === username) {
          if (users[i].password !== oldPassword) {
            let result: ChangePasswordResult = { success: false, message: '原密码错误' };
            return result;
          }
          users[i].password = newPassword;

          let prefs = await preferences.getPreferences(context, 'user_data');
          await prefs.put('users', JSON.stringify(users));
          await prefs.flush();

          let result: ChangePasswordResult = { success: true, message: '密码修改成功' };
          return result;
        }
      }
      let result: ChangePasswordResult = { success: false, message: '用户不存在' };
      return result;
    } catch (err) {
      console.error('修改密码失败: ' + JSON.stringify(err));
      let result: ChangePasswordResult = { success: false, message: '修改失败，请重试' };
      return result;
    }
  }

  static async getAllUsers(context: common.UIAbilityContext): Promise<UserInfo[]> {
    try {
      let prefs = await preferences.getPreferences(context, 'user_data');
      let usersStr: string = await prefs.get('users', '[]') as string;
      let users: UserInfo[] = JSON.parse(usersStr);
      return users;
    } catch (err) {
      console.error('读取用户列表失败: ' + JSON.stringify(err));
      return [];
    }
  }

  // ==================== 虚拟数据生成（用于演示） ====================

  static async generateDemoData(context: common.UIAbilityContext): Promise<void> {
    try {
      let existingRecords = await StorageUtil.getAllRecords(context);
      if (existingRecords.length > 0) {
        console.info('已有数据，不生成虚拟数据');
        return;
      }

      let records: HealthRecord[] = [];
      let today = new Date();

      for (let i = 59; i >= 0; i--) {
        let date = new Date();
        date.setDate(date.getDate() - i);
        let dateStr = `${date.getFullYear()}-${date.getMonth()+1}-${date.getDate()}`;

        let baseWeight = 68 + Math.random() * 3;
        let baseHeartRate = 72 + Math.random() * 10;
        let baseSleep = 6.5 + Math.random() * 2;
        let baseSteps = 6000 + Math.random() * 8000;

        if (i < 7) {
          baseWeight = baseWeight - 1.5 + Math.random() * 1;
        }
        let dayOfWeek = date.getDay();
        if (dayOfWeek === 0 || dayOfWeek === 6) {
          baseSteps = baseSteps * 0.7;
        }

        let record: HealthRecord = {
          date: dateStr,
          weight: Math.round(baseWeight * 10) / 10,
          heartRate: Math.round(baseHeartRate),
          sleepHours: Math.round(baseSleep * 10) / 10,
          steps: Math.round(baseSteps),
          systolicPressure: Math.round(115 + Math.random() * 20),
          diastolicPressure: Math.round(75 + Math.random() * 15),
          temperature: Math.round((36.3 + Math.random() * 0.8) * 10) / 10,
          waterIntake: Math.round((1500 + Math.random() * 1000) / 100) * 100,
          moodScore: Math.round(5 + Math.random() * 5)
        };

        records.push(record);
      }

      records.sort((a, b) => b.date.localeCompare(a.date));

      let prefs = await preferences.getPreferences(context, StorageUtil.PREFERENCES_NAME);
      await prefs.put('records', JSON.stringify(records));
      await prefs.flush();

      console.info('虚拟数据生成成功，共 ' + records.length + ' 条记录');
    } catch (err) {
      console.error('生成虚拟数据失败: ' + JSON.stringify(err));
    }
  }
}