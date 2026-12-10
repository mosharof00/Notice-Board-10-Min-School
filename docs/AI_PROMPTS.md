# AI usage log

Every prompt given to AI assistants (Claude Code and Codex) while building this project, verbatim and in order.

---

## 1. Planning

> Check the docs folder there have a instrucction of the assignment. It's a assignment of Ten Minutes School job cicular. I have to commplete it as high professional developer. The doc have all the instruction of the app. I want to do everything of the instruction.
> The app UI must be very attractive & clean based on their color, user friendly and professional. The code quality must be human redable and update.
>
> I have puted my boilerplate of the flutter app. First we have to clean the boilerplate a cording the assignment needs. But, do not remove the api featching flows like this. Also, choose a switable project name and use my name "mosharof.project-name.app" as bundle id, also rename the project name. remove others folders too like, web, linuc etc.
>
> So, mke a very well dadicated and  production level plan with tasks to complete the asssignment. I will add git later and add repo too.

## 2. Phase 0: clean the boilerplate

> yes, start phase 0

## 3. Phase 1: foundation

> start phase 1

## 4. Codex handoff

````text
This is some conversation and work with the claude for the project. Now I want to continue it with you.&#x20;



Me:
Check the docs folder there have a instrucction of the assignment. It's a assignment of Ten Minutes School job cicular. I have to commplete it as high professional developer. The doc have all the instruction of the app. I want to do everything of the instruction. \
The app UI must be very attractive & clean based on their color, user friendly and professional. The code quality must be human redable and update. \
\
I have puted my boilerplate of the flutter app. First we have to clean the boilerplate a cording the assignment needs. But, do not remove the api featching flows like this. Also, choose a switable project name and use my name "mosharof.project-name.app" as bundle id, also rename the project name. remove others folders too like, web, linuc etc. \
\
\
So, mke a very well dadicated and  production level plan with tasks to complete the asssignment. I will add git later and add repo too.\
Show less

Claude:
I've written the full plan to [docs/IMPLEMENTATION_PLAN.md]\(docs/IMPLEMENTATION_PLAN.md\). It's a plan only: I haven't changed anything in the boilerplate yet.\
\
\*\*Name and bundle ID\*\*\
\- Folder and Dart package: \`notice_board\`; app name: \*\*Notice Board\*\* (Bangla: নোটিশ বোর্ড).\
\- Bundle ID: \`mosharof.noticeboard.app\` on both Android and iOS. Android doesn't allow hyphens in app IDs, so it can't be \`notice-board\`.\
\- Only Android and iOS are kept; the web, linux, macos and windows folders go.\
\
\*\*What happens to your boilerplate\*\*\
\- \*\*Removed:\*\* GetX and all its modules, routes and widgets; \`flutter_screenutil\`; Hive; \`google_fonts\`; and about 12 other unused packages.\
\- \*\*Kept and moved to Riverpod:\*\* your Dio fetch flow (\`ApiClient.handleRequest\`, \`ApiException.fromDio\`, the repository interface + implementation pattern, and the \`Log\` wrapper).\
\- \*\*The mock API plugs into Dio itself\*\*, as a custom adapter, so your request code runs for real. Switching to a real server later means deleting one line.\
\
\*\*Gaps in the brief, and how I fill them\*\*\
\- \*\*Delay:\*\* it asks for both a 5 s and a 0.5 s delay. Loads will wait 5 s and saves about 0.8 s; both are easy to change.\
\- \*\*Times:\*\* the sample data has times only (\`"09:45:00"\`), but the wireframes show "2 h ago" and "Yesterday". I'll store full dates and shift them to "now" when the app starts, so the labels look right whenever it's graded.\
\- \*\*Offline error:\*\* "Turn off the internet" does nothing to a local mock. A connectivity check makes the offline error screen appear for real.\
\- \*\*Swipe bonus:\*\* marking a notice unread needs one extra mock endpoint, which I'll note in the README.\
\
\*\*Order of work\*\* (each phase ends with \`flutter analyze\` clean, tests passing and one commit):\
\
\| # | Phase |\
\|---|---|\
\| 0 | Clean the boilerplate: rename, bundle ID, remove platforms and GetX, new packages |\
\| 1 | Foundation: theme (light/dark), Bangla/English text, networking, routing, settings |\
\| 2 | Mock API: 12 notices, read flags kept in memory, debug switches to force a failure |\
\| 3 | Notices data and repository; read state saved so it survives a restart |\
\| 4 | The notices screen and every state (loading, empty, error, failed save), with tests |\
\| 5 | Bonus items, only after phase 4 is done |\
\| 6 | Polish: CI, app icon, release build check |\
\| 7 | README, AI prompt log, screenshots, 30-second recording |\
\| 8 | A file-by-file walkthrough so you can explain every choice, which the brief requires |\
\
The plan also includes design tokens and contrast checks, the logic for marking notices read and undoing it on failure, a testing plan, and a table that maps every requirement in the brief to a task.\
\
\*\*Two things you should know\*\*\
\- \*\*Git:\*\* the brief requires at least 3 meaningful commits. If git is only added at the end, you'll have one commit. I recommend a local \`git init\` at the end of phase 0; you can still add the GitHub repo later.\
\- \*\*AI prompt log:\*\* every prompt you send has to go word for word into \`docs/AI_PROMPTS.md\`. I'll keep it updated, starting with this message.\
\
When the folder is renamed, the file you have open in the IDE will go stale, so you'll need to reopen the project at \`ten_min_school/notice_board\`.\
\
Should I start phase 0? That means renaming the project folder to \`notice_board\`, deleting the web, linux, macos and windows folders and all the GetX code, setting the bundle ID to \`mosharof.noticeboard.app\`, swapping the packages, and running \`git init\` locally.

Me:&#x20;
yes, start phase 0

Clade:
81 files staged and no build artifacts included. I'll commit once the Android build confirms everything works.

Me:
start phase 1

Claude:
Phase 0 and phase 1 are both done and committed. \`flutter analyze\` reports no issues, all 21 tests pass, and the app runs on the iPhone simulator.\
\
\`\`\`\
1af16c8 feat(core): theme, localization, networking and app shell\
a410755 chore: bootstrap notice_board from boilerplate\
\`\`\`\
\
\*\*Phase 0: boilerplate cleaned\*\*\
\- The folder is now \`notice_board/\` and the bundle ID is \`mosharof.noticeboard.app\` on Android and iOS. A debug Android build succeeded, so the rename is wired correctly.\
\- The web, linux, macos and windows folders are gone, along with all GetX code and about 15 unused packages. Every package we use is on its latest version.\
\- Your fetch flow is kept: \`ApiClient.handleRequest\` and \`ApiException.fromDio\` work as before. The auth interceptor is gone, errors now carry a type instead of being matched by message, and the transport can be swapped for the mock API.\
\- Git is set up locally on \`main\`; you can add the remote whenever you like.\
\
\*\*Phase 1: foundation\*\*\
\- \*\*Theme:\*\* light and dark, built from the brief's colours. Spacing, corner radii and colours all come from the theme. \`#0891B2\` is too faint for small text on white (3.7:1, below the accessibility minimum), so small text uses a darker cyan, \`#0E7490\` (5.4:1).\
\- \*\*Bangla/English:\*\* every piece of user-facing text is in \`en.json\` and \`bn.json\`, with type-safe keys. Time labels like "2 h ago" work in both languages and use Bangla digits (২৫).\
\- \*\*Fonts:\*\* Inter and Noto Sans Bengali are bundled with the app. The boilerplate's \`google_fonts\` downloads fonts at runtime, so they'd fail in the offline error demo.\
\- \*\*Errors:\*\* they reach the screen as a few typed failures (network, server, unknown), each shown as friendly translated text, never a raw error.\
\- \*\*Offline check:\*\* before each request the app checks the connection, so turning off the internet produces a real error screen even though the API is a local mock.\
\- \*\*Also done:\*\* a settings sheet (language, plus theme System/Light/Dark, saved between launches), routing, and app setup.\
\
\*\*Checked on the simulator:\*\* the empty state matches the wireframe, Bangla text renders correctly in the bundled font, and dark mode looks right.\
\
\*\*Two problems inherited from the boilerplate, both fixed:\*\*\
\- \*\*iOS wouldn't build.\*\* Its custom CocoaPods file targeted iOS 14 and had leftover settings for unrelated packages. Every plugin we use ships as a Swift Package, so I removed CocoaPods and switched to Swift Package Manager, which is what Flutter recommends.\
\- \*\*The language-switch tests were flaky.\*\* easy_localization didn't load its translation files reliably inside widget tests. I added a test-only loader that reads the real JSON files, so the tests still check the actual translations.\
\
Your prompts so far are logged word for word in \`docs/AI_PROMPTS.md\`.\
\
Next is phase 2: the mock API, with the 12 notices in English and Bangla, read flags kept in memory, and the switches that make the next load or save fail.
````

## 5. Phase 3

> `Ok go for the next phase, but make sre test it yourself too. `

> Ok go for the next phase, but make sre test it yourself too. Also, commit them every little feature with a simple plain single line text.

## 6. Phase 4

> Go ahead

## 7. Review Codex work and polish the UI (Claude Code)

> I did some wok using CodeX too.  I think, codex complete phase 2. So check and continue work. The UI should acctractive and modern.
> Leave commit with little features with just a singe small one line text.

## 8. Phase 6: quality and polish (Claude Code)

> go for phase 6. You can use 10 minute school related icons from online to use in the app.

## 9. Phase 7: push the project root, README and demo video (Claude Code)

> By mistanekly I pushed root ten_min_school folder in my github repo, not the notice_board project root. So, please push the flutter project root folder notice_board in the repo first. And go for the last phase. Also, make a video  if you can. Make sure the redmi file will very organizely and easy to enderstandable, add some app screenshot too with it. @docs/IMPLEMENTATION_PLAN.md

## 10. Phase 8: interview readiness (Claude Code)

> go for phase 8
