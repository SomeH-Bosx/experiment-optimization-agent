
# 创建 GitHub Issues
# 使用前修改仓库名称

$repo = "SomeH-Bosx/experiment-optimization-agent"

$issues = @(
    @{
        Title = "[Research] 明确研究问题与研究范围"
        Labels = "research"
        Body = @"
## 目标
明确毕业设计的研究问题、研究目标、研究范围和预期贡献。

## 主要任务
- 明确 RQ1-RQ4
- 确定研究范围
- 明确研究创新点与局限
- 梳理研究技术路线

## 验收标准
- [ ] 研究问题明确
- [ ] 研究范围明确
- [ ] 研究贡献有合理依据
- [ ] 完成研究设计文档
"@
    },
    @{
        Title = "[Docs] 完成论文总体框架"
        Labels = "docs"
        Body = @"
## 目标
确定论文六章结构及章节内容。

## 主要任务
- 绪论
- 相关理论与关键技术
- 方法设计
- 系统设计与实现
- 实验验证
- 总结与展望

## 验收标准
- [ ] 六章结构确定
- [ ] 每章核心内容明确
- [ ] 研究问题与章节对应
"@
    },
    @{
        Title = "[Design] 设计系统总体架构"
        Labels = "research"
        Body = @"
## 目标
确定实验参数优化智能体的系统模块和调用关系。

## 主要任务
- Experiment Loader
- Optimizer Agent
- Parameter Validator
- Experiment Scheduler
- Adapter
- Feedback Analyzer
- Storage
- Decision Explainer

## 验收标准
- [ ] 完成系统架构图
- [ ] 明确模块职责
- [ ] 明确模块之间的数据流
"@
    },
    @{
        Title = "[Feature] 定义 Experiment Specification"
        Labels = "feature"
        Body = @"
## 目标
定义统一的实验描述文件结构。

## 主要任务
- 实验目标
- 参数空间
- 参数约束
- 评价指标
- 执行工具
- 实验预算

## 验收标准
- [ ] 定义 Schema
- [ ] 提供配置示例
- [ ] 定义字段校验规则
"@
    },
    @{
        Title = "[Chore] 初始化项目工程结构"
        Labels = "docs"
        Body = @"
## 目标
建立可维护的项目目录和基础工程配置。

## 主要任务
- 创建代码目录
- 创建测试目录
- 配置依赖管理
- 配置 .gitignore
- 编写 README

## 验收标准
- [ ] 项目结构建立
- [ ] 环境配置完成
- [ ] README 可以指导项目启动
"@
    }
)

foreach ($issue in $issues) {
    Write-Host "正在创建：$($issue.Title)"

    gh issue create `
        --repo $repo `
        --title $issue.Title `
        --body $issue.Body `
        --label $issue.Labels

    if ($LASTEXITCODE -ne 0) {
        Write-Host "创建失败，停止执行。" -ForegroundColor Red
        break
    }
}

Write-Host "批量创建任务结束。"
