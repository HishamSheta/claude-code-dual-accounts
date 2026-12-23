<p align="center">
  <img src="docs/images/banner.svg" alt="Claude Code: حسابان وذاكرة واحدة" width="100%">
</p>

<p align="center">
  <img alt="Windows 10/11" src="https://img.shields.io/badge/Windows-10%20%7C%2011-0078D4?logo=windows&logoColor=white">
  <img alt="VS Code" src="https://img.shields.io/badge/VS%20Code-Claude%20Code%20extension-007ACC?logo=visualstudiocode&logoColor=white">
  <img alt="PowerShell 5.1+" src="https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?logo=powershell&logoColor=white">
  <img alt="No admin needed" src="https://img.shields.io/badge/admin-not%20required-2EA44F">
</p>

<p align="center">
  <a href="README.md">English</a> · <b>العربية</b>
</p>

<div dir="rtl">

# Claude Code: حسابان وذاكرة واحدة

شغّل حساب Claude **شخصيًا** وحساب **عمل** في الوقت نفسه داخل VS Code، كل حساب في نافذة مستقلة. يتشارك الحسابان **ذاكرة المشاريع والمحادثات والـ skills والـ plugins نفسها**. وعندما يبلغ أحد الحسابين حد الاستخدام، افتح المشروع نفسه في النافذة الأخرى وأكمل عملك.

<table>
<tr>
<td width="50%" valign="top">
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/n1-dark.svg"><img src="docs/visuals/icons/n1-light.svg" width="24" height="24" alt=""></picture><br>
<b>حسابان جنبًا إلى جنب</b><br>
نسخة VS Code المعتادة لحساب، و`VS Code - Work` بشريط عنوان أحمر للحساب الآخر.
</td>
<td width="50%" valign="top">
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/n2-dark.svg"><img src="docs/visuals/icons/n2-light.svg" width="24" height="24" alt=""></picture><br>
<b>ذاكرة واحدة</b><br>
ملفات الذاكرة والمحادثات السابقة ونقاط الاسترجاع والخطط والـ skills والـ plugins كلها مشتركة.
</td>
</tr>
<tr>
<td width="50%" valign="top">
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/n3-dark.svg"><img src="docs/visuals/icons/n3-light.svg" width="24" height="24" alt=""></picture><br>
<b>المتابعة بالحساب الآخر</b><br>
افتح المحادثة نفسها من الـ History بالحساب الثاني.
</td>
<td width="50%" valign="top">
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/n4-dark.svg"><img src="docs/visuals/icons/n4-light.svg" width="24" height="24" alt=""></picture><br>
<b>الفتح من قائمة الزر الأيمن</b><br>
يضيف الأمر `Open with Code - Work` إلى قائمة الزر الأيمن للمجلدات.
</td>
</tr>
<tr>
<td width="50%" valign="top">
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/n5-dark.svg"><img src="docs/visuals/icons/n5-light.svg" width="24" height="24" alt=""></picture><br>
<b>آمن</b><br>
لا يعدّل `~/.claude` ولا إعدادات VS Code الحالية، وسكربت واحد يعيد كل شيء كما كان.
</td>
</tr>
</table>

---

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> المحتويات

- [المشكلة](#-المشكلة)
- [طريقة العمل](#-طريقة-العمل)
- [المتطلبات](#-المتطلبات)
- [التثبيت السريع](#-التثبيت-السريع)
- [الاستخدام اليومي](#-الاستخدام-اليومي)
- [الخيارات](#-الخيارات)
- [الإزالة](#-الإزالة)
- [الممكن وغير الممكن](#-الممكن-وغير-الممكن)
- [حل المشكلات](#-حل-المشكلات)
- [نصائح](#-نصائح)
- [هيكل المشروع](#-هيكل-المشروع)
- [الرخصة](#-الرخصة)

---

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> المشكلة

تحفظ إضافة Claude Code في VS Code بيانات تسجيل الدخول في مكان واحد لكل مستخدم ويندوز: `~/.claude`. فإذا سجّلت الدخول ببريد العمل في نافذة، تتحول **كل** نوافذ VS Code إلى ذلك الحساب. والإعداد الذي يمكنه تغيير ذلك (`claudeCode.environmentVariables`) مسجّل على مستوى الجهاز، فلا يمكن ضبطه لكل مشروع على حدة.

وإذا فصلت الحسابين بالطريقة المعتادة، أي بمجلد إعدادات لكل حساب، تحصل على ذاكرتين منفصلتين، وهذا تحديدًا ما لا تريده.

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/flow-dark.svg"><img src="docs/visuals/icons/flow-light.svg" width="22" height="22" alt=""></picture> طريقة العمل

<p align="center">
  <img src="docs/images/architecture.svg" alt="نسختان من VS Code، ومجلدا إعدادات، ومجلدات مشتركة عبر Junctions" width="100%">
</p>

1. **نسخة ثانية من VS Code.** عند تشغيل VS Code بالخيار `--user-data-dir` يصبح نسخة مستقلة تمامًا بإعداداتها، لكنه يستخدم مجلد الإضافات نفسه، فتجد إضافاتك فيه من البداية.
2. **مجلد إعدادات ثانٍ لـ Claude.** تمرّر هذه النسخة إلى إضافة Claude المتغير `CLAUDE_CONFIG_DIR=~/.claude-work`، فيصبح لها تسجيل دخول مستقل.
3. **مجلدات مشتركة عبر Junctions.** داخل `~/.claude-work` تكون مجلدات البيانات *Junctions*، أي روابط تشير إلى المجلدات نفسها في `~/.claude`. يقرأ الحسابان ويكتبان في الملفات نفسها، دون الحاجة إلى صلاحيات المسؤول.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/visuals/shared-ar-dark.svg">
    <img src="docs/visuals/shared-ar-light.svg" alt="المشترك والمستقل" width="100%">
  </picture>
</p>

| | مشترك | مستقل لكل حساب |
|---|:---:|:---:|
| ذاكرة المشاريع والمحادثات (`projects/`) | ✅ | |
| نقاط الاسترجاع (`file-history/`) | ✅ | |
| الخطط والمهام (`plans/`, `tasks/`) | ✅ | |
| الـ skills والـ plugins والـ agents والـ commands | ✅ | |
| ملف `CLAUDE.md` العام | ✅ يُقرأ عبر `@~/.claude/CLAUDE.md` | |
| ملف `CLAUDE.md` داخل كل مشروع | ✅ موجود داخل المشروع | |
| تسجيل الدخول وحد الاستخدام | | ✅ |
| `settings.json` (الصلاحيات والنموذج) | | ✅ يُنسخ مرة واحدة |
| خوادم MCP | | ✅ تُنسخ مرة واحدة |

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://skillicons.dev/icons?i=powershell,vscode,windows&theme=dark">
    <img src="https://skillicons.dev/icons?i=powershell,vscode,windows&theme=light" alt="powershell, vscode, windows" height="48">
  </picture>
</p>

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> المتطلبات

- Windows 10 أو 11
- [VS Code](https://code.visualstudio.com/) مثبّت للمستخدم في `%LOCALAPPDATA%\Programs\Microsoft VS Code`، أو حدّد المسار بالخيار `-CodeExe`
- [إضافة Claude Code](https://marketplace.visualstudio.com/items?itemName=anthropic.claude-code)، مع تسجيل الدخول فيها مرة واحدة على الأقل بحسابك الأساسي
- حسابان في Claude
- Windows PowerShell 5.1 (مضمّن في ويندوز) أو PowerShell 7

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> التثبيت السريع

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/visuals/steps-ar-dark.svg">
    <img src="docs/visuals/steps-ar-light.svg" alt="البدء في ثلاث خطوات" width="100%">
  </picture>
</p>


**1. حمّل السكربتات**

</div>

```powershell
git clone https://github.com/HishamSheta/claude-code-dual-accounts.git
```
```powershell
cd claude-code-dual-accounts
```

<div dir="rtl">

**2. شغّل التجهيز**

</div>

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1
```

<div dir="rtl">

يمكن تشغيل السكربت أكثر من مرة بأمان: أي شيء موجود من قبل يُكتب بجانبه `[skip]` ولا يُعدَّل.

**3. سجّل الدخول مرة واحدة**

افتح **VS Code - Work** من سطح المكتب، ثم افتح لوحة Claude وسجّل الدخول بحساب العمل. تبقى نسخة VS Code المعتادة على حسابك الحالي.

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> الاستخدام اليومي

<p align="center">
  <img src="docs/images/side-by-side.svg" alt="نسخة VS Code المعتادة بالحساب الشخصي بجانب نسخة VS Code - Work الحمراء" width="100%">
</p>

| إذا أردت… | فافعل هذا |
|---|---|
| العمل على مشروع شخصي | افتحه في VS Code المعتاد (أو بالزر الأيمن ← **Open with Code**) |
| العمل على مشروع للعمل | افتحه في **VS Code - Work** (أو بالزر الأيمن ← **Open with Code - Work**) |
| استخدام الحسابين معًا | مشروع في كل نافذة |
| المتابعة بعد بلوغ أحد الحسابين حد الاستخدام | اتبع الخطوات التالية |

<p align="center">
  <img src="docs/images/context-menu.svg" alt="قائمة الزر الأيمن وفيها Open with Code - Work" width="620">
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/visuals/memory-ar-dark.svg">
    <img src="docs/visuals/memory-ar-light.svg" alt="ذاكرة واحدة وتسجيلا دخول" width="100%">
  </picture>
</p>

### التبديل بين الحسابين عند بلوغ حد الاستخدام

</div>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/visuals/limit-ar-dark.svg">
    <img src="docs/visuals/limit-ar-light.svg" alt="التبديل عند بلوغ الحد" width="100%">
  </picture>
</p>

<div dir="rtl">

المحادثة والذاكرة ونقاط الاسترجاع موجودة بالفعل، لأن النافذتين تستخدمان مجلد `projects/` نفسه.

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> الخيارات

</div>

```powershell
.\scripts\setup.ps1 -Name Client -Color '#1E5A8B'
```

<div dir="rtl">

| الخيار | القيمة الافتراضية | الوصف |
|---|---|---|
| `-Name` | `Work` | اسم الحساب الثاني، بحروف وأرقام فقط. ينشئ `~/.claude-<name>` و`Code-<Name>` و`VS Code - <Name>`. |
| `-Color` | `#8B1E1E` | لون شريط العنوان وشريط الحالة في النسخة الثانية. |
| `-CodeExe` | مسار VS Code للمستخدم | مسار `Code.exe` إذا كان VS Code مثبّتًا لكل المستخدمين. |
| `-NoShortcut` | غير مفعّل | بدون اختصار على سطح المكتب. |
| `-NoContextMenu` | غير مفعّل | بدون إضافة أمر إلى قائمة الزر الأيمن. |

تريد حسابًا ثالثًا؟ شغّل السكربت مرة أخرى بقيمة مختلفة للخيار `-Name`.

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> الإزالة

أغلق نافذة `VS Code - Work`، ثم شغّل:

</div>

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\uninstall.ps1
```

<div dir="rtl">

يحذف هذا الأمر تسجيل دخول الحساب الثاني، وبيانات نسخة `Code-Work`، والاختصار، والأمر المضاف إلى القائمة. **لا تُمسّ ذاكرتك ومحادثاتك في `~/.claude`**، لأن السكربت يفك الروابط أولًا قبل حذف أي شيء.

يطلب السكربت تأكيدًا قبل الحذف. وإذا كان التجهيز باسم آخر، فمرّر الاسم نفسه:

</div>

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\uninstall.ps1 -Name Client
```

<div dir="rtl">

> [!WARNING]
> لا تحذف `~/.claude-work` بالأمر `Remove-Item -Recurse` في Windows PowerShell 5.1، فهذا الأمر يتبع الروابط وقد يحذف البيانات الحقيقية في `~/.claude`. استخدم `uninstall.ps1`.

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> الممكن وغير الممكن

| الحالة | ممكن؟ | ملاحظات |
|---|:---:|---|
| حسابان في الوقت نفسه بذاكرة مشتركة | **نعم** | وهذا ما يقدّمه هذا المشروع |
| نسخة VS Code واحدة، والتبديل بالأمر **Claude Code: Logout** ثم تسجيل الدخول من جديد | **نعم** | بدون أي تجهيز، لكن بحساب واحد في كل مرة |
| VS Code مع محرر آخر مبني عليه (مثل Antigravity أو Cursor) | **نعم** | الفكرة نفسها، بإضافة الإعداد نفسه في المحرر الآخر |
| حساب مختلف لكل نافذة **داخل نسخة VS Code واحدة** | **لا** | تسجيل الدخول والإعداد يُطبَّقان على النسخة كلها |
| التبديل التلقائي إلى الحساب الثاني عند بلوغ حد الاستخدام | **لا** | يتم التبديل بفتح المشروع في النافذة الأخرى |
| مشاركة ذاكرة **محادثات claude.ai** بين الحسابين | **لا** | هذه الذاكرة محفوظة على الخادم لكل حساب |
| تعديل الحسابين **المشروع نفسه في اللحظة نفسها** | **جزئيًا** | ممكن، لكن قد يكتب أحدهما فوق تعديلات الآخر |

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> حل المشكلات

<details>
<summary><b>نسخة VS Code - Work ما زالت تعرض حسابي الشخصي</b></summary>

تأكد من أن الملف `%APPDATA%\Code-Work\User\settings.json` يحتوي على `claudeCode.environmentVariables` ومعه `CLAUDE_CONFIG_DIR`، ثم أغلق **كل** نوافذ `VS Code - Work` وافتحه من جديد.
</details>

<details>
<summary><b>الأمر "Open with Code - Work" لا يظهر في قائمة الزر الأيمن</b></summary>

في Windows 11 اضغط **Show more options** أولًا. وإذا لم يظهر بعد ذلك، أغلق File Explorer وافتحه من جديد.
</details>

<details>
<summary><b>رسالة "running scripts is disabled on this system"</b></summary>

شغّل السكربت بالأمر `powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1`، وهو يتجاوز السياسة لهذا التشغيل فقط.
</details>

<details>
<summary><b>VS Code مثبّت لكل المستخدمين</b></summary>

حدّد المسار: `.\scripts\setup.ps1 -CodeExe "C:\Program Files\Microsoft VS Code\Code.exe"`
</details>

<details>
<summary><b>نسخة Work تحذّر من مفتاح مكرر في settings.json</b></summary>

إعداداتك الأساسية كانت تحتوي على `workbench.colorCustomizations` من قبل. يضيف السكربت الجزء الخاص به في النهاية، فيكون هو المطبَّق. وإذا أردت إخفاء التحذير، فادمج الجزأين يدويًا.
</details>

<details>
<summary><b>حساب العمل يطلب مني الوثوق بالمجلد مرة أخرى</b></summary>

هذا متوقع. الثقة بالمجلدات تُحفظ في إعدادات كل حساب على حدة (`.claude.json`)، لا في المجلدات المشتركة. وافق مرة واحدة لكل مشروع.
</details>

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> نصائح

- **أنشئ ملف `CLAUDE.md` في كل مشروع**، ويمكن للأمر `/init` إنشاؤه لك. ينتقل هذا الملف مع المشروع، فيفهم أي حساب المشروعَ فور فتحه.
- **اطلب من Claude تحديث قسم صغير بعنوان "الحالة / الخطوة التالية"** في هذا الملف، لتتابع بسهولة إذا بدّلت الحساب في منتصف العمل.
- **احفظ تعديلاتك بـ Commit قبل تبديل الحساب.**
- **لا تشغّل Claude على المشروع نفسه في النافذتين في الوقت نفسه.**
- **راجع سياسة جهة عملك** قبل استخدام حساب العمل في مشاريعك الشخصية أو العكس.

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> هيكل المشروع

</div>

```text
claude-code-dual-accounts/
├── README.md              التوثيق بالإنجليزية
├── README.ar.md           التوثيق بالعربية
├── LICENSE                رخصة MIT
├── scripts/
│   ├── setup.ps1          يجهّز الحساب الثاني
│   └── uninstall.ps1      يزيل التجهيز ويُبقي البيانات المشتركة
└── docs/
    ├── images/            الرسومات (SVG)
    └── visuals/           رسومات الصفحة (SVG)
```

<div dir="rtl">

## <picture><source media="(prefers-color-scheme: dark)" srcset="docs/visuals/icons/dot-dark.svg"><img src="docs/visuals/icons/dot-light.svg" width="22" height="22" alt=""></picture> الرخصة

[MIT](LICENSE) © 2026 هشام شتا

---

<p align="center"><sub>هذا المشروع غير تابع لـ Anthropic ولا Microsoft. Claude وVS Code علامتان تجاريتان لمالكيهما.</sub></p>

</div>
