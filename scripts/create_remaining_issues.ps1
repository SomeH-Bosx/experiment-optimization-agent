# 批量创建毕业设计剩余 Issues（#6-#33）
# 使用前请修改 $repo。脚本会自动创建 Labels，并跳过已存在的同名 Issue。

$repo = "SomeH-Bosx/experiment-optimization-agent"

$labelDefinitions = @(
    @{ Name = "research";   Color = "1D76DB"; Description = "研究设计与研究问题" },
    @{ Name = "docs";       Color = "0075CA"; Description = "文档与论文" },
    @{ Name = "feature";    Color = "A2EEEF"; Description = "新功能开发" },
    @{ Name = "test";       Color = "D4C5F9"; Description = "测试与验证" },
    @{ Name = "experiment"; Color = "FBCA04"; Description = "实验运行与分析" },
    @{ Name = "bug";        Color = "D73A4A"; Description = "问题修复" },
    @{ Name = "chore";      Color = "EDEDED"; Description = "工程维护任务" }
)

Write-Host "`n检查 Labels..." -ForegroundColor Cyan
foreach ($label in $labelDefinitions) {
    gh label create $label.Name --repo $repo --color $label.Color --description $label.Description --force
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Label 操作失败：$($label.Name)" -ForegroundColor Yellow
    }
}

$issues = @(

@{ Title="[Feature] 实现 Experiment Loader"; Labels=@("feature"); Body=@"
## 目标
读取实验描述配置，并解析为系统内部统一的实验对象。

## 主要任务
- 读取 YAML 或 JSON 实验配置
- 解析目标、参数空间、约束、指标和预算
- 检查必需字段
- 输出统一实验配置对象

## 验收标准
- [ ] 能读取有效配置
- [ ] 缺少必需字段时给出明确错误
- [ ] 与 Experiment Specification Schema 一致
- [ ] 提供配置示例和单元测试

## 建议分支
`feature/experiment-loader`
"@ },

@{ Title="[Feature] 实现 Parameter Validator"; Labels=@("feature","test"); Body=@"
## 目标
校验候选参数，阻止非法参数进入实验执行环节。

## 主要任务
- 校验参数类型、数值范围和类别选项
- 检查必填参数和未知参数
- 返回结构化校验结果和错误信息

## 验收标准
- [ ] 合法参数通过
- [ ] 越界参数被拒绝
- [ ] 非法类别被拒绝
- [ ] 缺失参数和未知参数有明确提示
- [ ] 有正常与异常情况的单元测试

## 建议分支
`feature/parameter-validator`
"@ },

@{ Title="[Feature] 实现 SVM 实验适配器"; Labels=@("feature","test"); Body=@"
## 目标
将 SVM 超参数优化任务封装为统一实验执行接口。

## 主要任务
- 加载 Wisconsin Breast Cancer 数据集
- 定义数据预处理流程
- 使用 Pipeline 避免数据泄漏
- 根据输入参数构建并训练 SVM
- 执行交叉验证并返回指标
- 记录随机种子、运行时间和异常信息

## 验收标准
- [ ] Adapter 接收统一参数对象
- [ ] 能完成一次 SVM 实验
- [ ] 返回统一格式的指标与状态
- [ ] 流程可复现
- [ ] 有最小运行示例和测试

## 建议分支
`feature/svm-adapter`
"@ },

@{ Title="[Design] 设计统一 Trial 数据结构"; Labels=@("research","docs"); Body=@"
## 目标
定义一次实验试验（Trial）的统一记录格式。

## 主要字段
- experiment_id、trial_id
- 参数配置和评价指标
- 执行状态、随机种子、运行时间
- 错误信息、创建时间和必要版本信息

## 验收标准
- [ ] 定义字段及数据类型
- [ ] 区分成功、失败和运行中状态
- [ ] 定义统一序列化格式
- [ ] 提供 Trial 示例
- [ ] 明确与 Adapter、Storage 的接口关系

## 建议分支
`feature/trial-schema`
"@ },

@{ Title="[Feature] 实现 Random Search 基线"; Labels=@("feature","experiment"); Body=@"
## 目标
实现随机搜索基线，在统一参数空间和评价接口下提出候选并执行实验。

## 主要任务
- 根据参数类型生成随机候选
- 支持固定随机种子
- 控制 Trial 数量或评估预算
- 通过统一 Adapter 执行实验
- 保存 Trial 结果

## 验收标准
- [ ] 支持数值和类别参数
- [ ] 相同随机种子下候选序列可复现
- [ ] 遵守预算限制
- [ ] 输出统一 Trial 记录

## 建议分支
`feature/baseline-optimizers`
"@ },

@{ Title="[Feature] 实现 Grid Search 基线"; Labels=@("feature","experiment"); Body=@"
## 目标
实现网格搜索基线，并在统一实验接口下运行。

## 主要任务
- 根据离散网格生成参数组合
- 计算网格组合总数
- 支持预算限制或提示组合数量超限
- 调用统一 Adapter 执行
- 保存 Trial 结果

## 验收标准
- [ ] 参数组合生成正确
- [ ] 不重复执行相同组合（除非实验设计要求）
- [ ] 预算限制行为明确
- [ ] 输出统一 Trial 记录
- [ ] 说明网格规模与预算的关系

## 建议分支
`feature/baseline-optimizers`
"@ },

@{ Title="[Feature] 接入 Optuna TPE 基线"; Labels=@("feature","experiment"); Body=@"
## 目标
接入 Optuna TPE，作为传统模型驱动优化方法的对照基线。

## 主要任务
- 将统一参数空间映射到 Optuna Search Space
- 配置目标方向和评价指标
- 控制 Trial 数量
- 转换为统一 Trial 记录

## 验收标准
- [ ] TPE 能完成优化
- [ ] 参数类型和边界映射正确
- [ ] 预算控制有效
- [ ] 输出统一 Trial 记录
- [ ] 记录 Optuna 版本和关键配置

## 建议分支
`feature/baseline-optimizers`
"@ },

@{ Title="[Test] 完成传统优化基线测试"; Labels=@("test","experiment"); Body=@"
## 目标
验证 Random Search、Grid Search 和 Optuna TPE 的实现及流程一致性。

## 主要任务
- 检查参数空间、评价函数和数据划分
- 检查预算统计方式
- 检查结果记录完整性
- 运行小规模冒烟测试

## 验收标准
- [ ] 三种基线均能运行
- [ ] 输入输出格式一致
- [ ] 预算统计口径明确
- [ ] 随机性控制方式有记录
- [ ] 测试结果和限制写入文档

## 建议分支
`test/baseline-evaluation`
"@ },

@{ Title="[Feature] 实现 LLM Client"; Labels=@("feature"); Body=@"
## 目标
封装大模型调用接口，使 Agent 不直接依赖具体模型供应商。

## 主要任务
- 统一模型调用入口
- 管理模型名称和连接配置
- 支持超时、重试和异常处理
- 解析模型响应
- 从环境变量读取密钥

## 验收标准
- [ ] 能调用至少一种配置的模型
- [ ] 模型配置与 Agent 逻辑分离
- [ ] 超时和调用失败有明确处理
- [ ] 不提交真实 API Key
- [ ] 有 Mock 或可重复调用测试

## 建议分支
`feature/llm-client`
"@ },

@{ Title="[Feature] 设计参数优化 Prompt"; Labels=@("feature","docs"); Body=@"
## 目标
设计提示词模板，使模型根据实验目标、参数空间和历史反馈提出候选参数。

## 主要任务
- 定义系统角色和任务说明
- 组织实验目标、约束和历史反馈
- 规定结构化输出格式
- 明确模型不得修改实验目标和评价标准

## 验收标准
- [ ] Prompt 与业务代码分离
- [ ] 输出字段和 Schema 一致
- [ ] 覆盖无历史数据的首轮情况
- [ ] 有正常、异常和边界示例
- [ ] 记录 Prompt 版本

## 建议分支
`feature/optimizer-prompt`
"@ },

@{ Title="[Feature] 实现 Optimizer Agent"; Labels=@("feature"); Body=@"
## 目标
实现基于 LLM 反馈的参数优化 Agent，根据实验描述和历史 Trial 提出下一轮候选参数。

## 主要任务
- 接收 Experiment Specification
- 读取历史 Trial
- 组织模型输入上下文
- 调用 LLM Client
- 解析结构化候选参数
- 返回候选参数及决策说明

## 验收标准
- [ ] 能读取实验目标和参数空间
- [ ] 能读取历史反馈
- [ ] 能调用配置的 LLM
- [ ] 能解析结构化输出
- [ ] 模型输出异常时有明确错误处理
- [ ] 有单元测试和最小运行示例

## 不在本 Issue 范围内
- 不负责实际执行实验
- 不负责参数合法性的最终校验
- 不负责实验结果持久化

## 建议分支
`feature/optimizer-agent`
"@ },

@{ Title="[Feature] 实现 Agent 参数校验流程"; Labels=@("feature","test"); Body=@"
## 目标
将 Agent 输出与 Parameter Validator 连接，确保非法候选不会进入实验执行环节。

## 主要任务
- 接收 Agent 结构化输出
- 调用 Parameter Validator
- 处理格式错误和参数错误
- 定义有限次数的修正或重新请求策略
- 记录校验失败原因

## 验收标准
- [ ] 合法候选进入后续流程
- [ ] 非法候选被拦截
- [ ] 重试次数有上限
- [ ] 失败原因可追踪
- [ ] 有集成测试

## 建议分支
`feature/agent-validation`
"@ },

@{ Title="[Feature] 实现 Experiment Scheduler"; Labels=@("feature"); Body=@"
## 目标
统一管理 Trial 执行顺序、预算、状态和停止条件。

## 主要任务
- 接收经过校验的候选参数
- 调用对应 Adapter
- 管理 Trial 状态
- 统计已用预算
- 判断停止条件
- 处理执行异常

## 验收标准
- [ ] 能执行一次 Trial
- [ ] 能连续执行多个 Trial
- [ ] 预算不会被意外突破
- [ ] 失败 Trial 有明确状态
- [ ] 停止条件可配置
- [ ] 有调度流程测试

## 建议分支
`feature/experiment-scheduler`
"@ },

@{ Title="[Feature] 实现 Feedback Analyzer"; Labels=@("feature"); Body=@"
## 目标
将历史 Trial 转换为 Agent 可使用的标准化反馈信息。

## 主要任务
- 汇总历史参数和评价指标
- 识别当前最优 Trial
- 计算与上一轮或历史最优的差异
- 整理失败和异常记录
- 控制反馈上下文长度

## 验收标准
- [ ] 正确汇总历史 Trial
- [ ] 最优 Trial 识别符合目标方向
- [ ] 指标变化计算正确
- [ ] 失败记录不会被误当作有效结果
- [ ] 输出结构稳定并有测试

## 建议分支
`feature/feedback-analyzer`
"@ },

@{ Title="[Feature] 实现 Agent 完整迭代闭环"; Labels=@("feature","test"); Body=@"
## 目标
集成已有模块，完成从实验配置到多轮反馈优化的端到端流程。

## 主要任务
- 读取实验配置
- 获取历史 Trial
- 调用 Optimizer Agent
- 校验候选参数
- 调度 Adapter 执行
- 分析反馈并保存记录
- 根据预算和停止条件判断是否继续

## 验收标准
- [ ] 能完成至少两轮连续优化
- [ ] 每轮输入输出均有记录
- [ ] 非法参数不会进入 Adapter
- [ ] 预算和停止条件有效
- [ ] 端到端测试通过
- [ ] 提供可复现运行命令

## 建议分支
`feature/agent-workflow`
"@ },

@{ Title="[Feature] 实现实验记录存储"; Labels=@("feature"); Body=@"
## 目标
持久化保存实验配置、Trial 结果和 Agent 决策记录。

## 主要任务
- 设计存储结构
- 保存 Experiment 和 Trial
- 保存模型调用与决策元数据
- 支持按 experiment_id 查询历史记录
- 明确数据版本和文件组织方式

## 验收标准
- [ ] 运行结束后记录不会丢失
- [ ] 能按实验 ID 读取历史
- [ ] 关键字段可追溯
- [ ] 存储格式有文档
- [ ] 有读写测试

## 建议分支
`feature/experiment-storage`
"@ },

@{ Title="[Feature] 实现参数选择解释与结果解释"; Labels=@("feature","test"); Body=@"
## 目标
为 Agent 参数选择和实验结果提供基于真实记录的解释，增强决策可追溯性。

## 主要任务
- 记录候选参数及选择理由
- 引用相关历史 Trial ID
- 记录预期改善方向和不确定性
- 比较实际结果与预期
- 生成结果观察和下一步建议

## 验收标准
- [ ] 参数选择解释与候选参数对应
- [ ] 引用的 Trial ID 真实存在
- [ ] 解释中的指标数值与存储记录一致
- [ ] 明确区分预期和实际结果
- [ ] 不把自然语言解释当成因果证明
- [ ] 有解释记录测试

## 建议分支
`feature/decision-explainer`
"@ },

@{ Title="[Feature] 实现实验报告生成"; Labels=@("feature","docs"); Body=@"
## 目标
将实验配置、Trial 结果、优化过程和决策记录整理为可阅读报告。

## 主要任务
- 汇总实验目标和参数空间
- 展示最优参数及评价指标
- 汇总 Trial 数量、失败情况和运行成本
- 展示指标变化和决策记录
- 导出 Markdown 等约定格式

## 验收标准
- [ ] 报告数据来自真实存储记录
- [ ] 关键指标计算正确
- [ ] 能展示最优 Trial
- [ ] 能说明失败 Trial 和预算使用情况
- [ ] 报告格式稳定

## 建议分支
`feature/experiment-report`
"@ },

@{ Title="[Experiment] 完成 Agent 反馈机制消融实验"; Labels=@("experiment"); Body=@"
## 目标
评估历史反馈机制对 Agent 参数优化表现的影响。

## 实验设计
- Agent-A：不读取历史反馈，依据实验描述提出候选
- Agent-B：读取历史参数和评价结果，基于反馈提出候选

## 主要任务
- 固定数据、搜索空间和评价函数
- 明确两组预算和重复次数
- 运行实验并保存原始 Trial
- 统计性能、稳定性和成本差异

## 验收标准
- [ ] 实验变量和控制条件明确
- [ ] 预算口径一致
- [ ] 原始结果可追溯
- [ ] 完成统计分析
- [ ] 如实报告正面、负面或不显著结果

## 建议分支
`experiment/feedback-ablation`
"@ },

@{ Title="[Experiment] 完成 SVM 正式重复实验"; Labels=@("experiment"); Body=@"
## 目标
按照预先确定的方案，完成 SVM 超参数优化正式重复实验。

## 主要任务
- 固定数据集、预处理和评价指标
- 固定或记录随机种子及交叉验证划分
- 运行 Random Search、Grid Search、TPE 和 LLM Agent
- 按方案进行至少 20 次独立重复
- 保存原始结果和运行日志

## 验收标准
- [ ] 实验预算和重复定义明确
- [ ] 各方法评价流程公平
- [ ] 原始数据完整保存
- [ ] 失败运行有记录
- [ ] 环境和依赖版本可追溯

## 建议分支
`experiment/svm-evaluation`
"@ },

@{ Title="[Analysis] 完成实验结果统计分析"; Labels=@("experiment","test"); Body=@"
## 目标
对正式实验结果进行统计汇总和可视化分析。

## 主要任务
- 计算均值和标准差
- 比较最优值和优化过程
- 统计成功率和失败率
- 分析运行时间及模型调用成本
- 生成论文所需图表和表格

## 验收标准
- [ ] 分析脚本可重复运行
- [ ] 图表数据与原始记录一致
- [ ] 统计口径明确
- [ ] 解释不超出数据支持范围
- [ ] 输出论文可用图表和分析说明

## 建议分支
`experiment/result-analysis`
"@ },

@{ Title="[Research] 确定第二实验类型与评价指标"; Labels=@("research","docs"); Body=@"
## 目标
与导师讨论后，确定第二个异构实验案例及可执行方案。

## 候选方向
- 教学方案优化
- 认知负荷与学习材料优化
- 认知行为实验优化

## 需要确认
- 是否有教师或研究人员合作
- 是否有参与者和数据资源
- 是否需要知情同意或伦理审批
- 参数、目标和评价指标是否可信
- 能否在毕业设计周期内完成

## 验收标准
- [ ] 与导师确认实验方向
- [ ] 明确参数和评价指标
- [ ] 明确数据与参与者来源
- [ ] 明确伦理和执行要求
- [ ] 形成第二实验设计文档

## 备注
资源和方案未确认前，不阻塞第一实验和核心系统开发。
"@ },

@{ Title="[Feature] 实现第二实验 Adapter"; Labels=@("feature"); Body=@"
## 目标
为经导师确认的第二个异构实验实现 Adapter，验证统一接口的可扩展性。

## 主要任务
- 根据第二实验定义输入参数
- 实现实验执行接口
- 将原始结果转换为统一 Trial 反馈
- 处理异常和必要的人工审核
- 尽量不修改 Agent 核心流程

## 验收标准
- [ ] 第二实验配置符合统一 Specification
- [ ] Adapter 实现统一接口
- [ ] 输出符合 Trial Schema
- [ ] 执行过程和结果可追溯
- [ ] 记录必要的核心代码改动

## 前置条件
第二实验类型、数据来源、评价指标和执行权限已确认。
"@ },

@{ Title="[Experiment] 验证跨领域适配能力"; Labels=@("experiment","test"); Body=@"
## 目标
验证统一框架能否在尽量不修改 Agent 核心流程的情况下接入第二种实验。

## 主要任务
- 使用第二实验配置运行系统
- 检查 Loader、Validator、Scheduler 和 Adapter 协作
- 记录新增配置和适配代码
- 记录核心模块是否需要修改
- 分析框架适用边界

## 验收标准
- [ ] 第二实验能够通过统一流程执行
- [ ] 输入输出符合统一数据结构
- [ ] 记录适配所需改动量
- [ ] 记录无法统一的领域特定部分
- [ ] 结论与实际验证范围一致

## 建议分支
`experiment/cross-domain-validation`
"@ },

@{ Title="[Docs] 完成论文初稿"; Labels=@("docs"); Body=@"
## 目标
根据实际完成的研究设计、系统实现和实验结果撰写论文初稿。

## 主要任务
- 完成绪论和相关工作
- 完成方法设计章节
- 根据实际代码撰写系统设计与实现
- 根据真实实验数据撰写实验章节
- 完成总结与展望

## 验收标准
- [ ] 章节结构完整
- [ ] 研究问题与实验结果对应
- [ ] 系统描述与实际代码一致
- [ ] 图表和数据可追溯
- [ ] 引用格式基本完整
- [ ] 明确说明局限性

## 建议分支
`docs/thesis-draft`
"@ },

@{ Title="[Test] 完成系统测试与答辩 Demo"; Labels=@("test"); Body=@"
## 目标
验证答辩版本系统可运行性，并准备稳定演示流程。

## 主要任务
- 检查环境安装和启动步骤
- 检查配置文件和示例数据
- 测试正常执行和异常处理
- 检查日志、结果和报告
- 准备演示数据与演示脚本

## 验收标准
- [ ] 按 README 能从干净环境启动
- [ ] 核心流程能够完整演示
- [ ] 异常情况有可理解提示
- [ ] 不依赖未说明的本地文件
- [ ] 演示数据和结果可复现
- [ ] 答辩演示流程经过彩排

## 建议分支
`test/final-demo`
"@ },

@{ Title="[Docs] 完成论文与项目最终版本"; Labels=@("docs","chore"); Body=@"
## 目标
整理毕业设计最终交付物，确保论文、代码、实验结果和使用文档一致。

## 主要任务
- 校对论文内容、格式和引用
- 更新 README 和运行说明
- 更新系统架构图和流程图
- 整理实验配置、结果和必要日志
- 检查仓库敏感信息和无关文件
- 标记最终稳定版本

## 验收标准
- [ ] 论文与系统实际实现一致
- [ ] 实验结论有数据支持
- [ ] 项目启动说明完整
- [ ] 关键实验可复现
- [ ] 仓库无密钥和敏感数据
- [ ] 创建最终版本 Tag

## 建议分支
`docs/thesis-final`
"@ }

)

Write-Host "`n读取现有 Issues..." -ForegroundColor Cyan
$existingJson = gh issue list --repo $repo --state all --limit 500 --json title
if ($LASTEXITCODE -ne 0) {
    Write-Host "读取失败，请检查仓库名、gh 登录状态和权限。" -ForegroundColor Red
    exit 1
}

$existingTitles = @{}
foreach ($item in @($existingJson | ConvertFrom-Json)) {
    $existingTitles[$item.title] = $true
}

$created = 0
$skipped = 0
$failed = 0

foreach ($issue in $issues) {
    if ($existingTitles.ContainsKey($issue.Title)) {
        Write-Host "跳过（已存在）：$($issue.Title)" -ForegroundColor Yellow
        $skipped++
        continue
    }

    Write-Host "`n创建：$($issue.Title)" -ForegroundColor Cyan
    $labelArgs = @()
    foreach ($labelName in $issue.Labels) {
        $labelArgs += @("--label", $labelName)
    }

    $ghArgs = @("issue", "create", "--repo", $repo, "--title", $issue.Title, "--body", $issue.Body) + $labelArgs
    & gh @ghArgs

    if ($LASTEXITCODE -eq 0) {
        $created++
        $existingTitles[$issue.Title] = $true
        Write-Host "创建成功。" -ForegroundColor Green
    } else {
        $failed++
        Write-Host "创建失败，继续处理下一项。" -ForegroundColor Red
    }
}

Write-Host "`n========== 执行结果 ==========" -ForegroundColor Cyan
Write-Host "成功创建：$created" -ForegroundColor Green
Write-Host "跳过重复：$skipped" -ForegroundColor Yellow
Write-Host "创建失败：$failed" -ForegroundColor Red
Write-Host "`n查看 Issues：gh issue list --repo $repo" -ForegroundColor Cyan
