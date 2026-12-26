# 实验参数优化智能体系统总体架构设计

> **项目名称**：基于大模型反馈的实验参数优化智能体设计与实现
> **文档编号**：04
> **文档状态**：设计初稿
> **版本**：v1.0
> **关联 Issue**：#3

## 一、设计目标

本系统旨在设计一个面向异构实验参数优化任务的智能体协调框架。

系统通过统一实验描述、LLM反馈决策、参数合法性校验、实验工具适配、标准化反馈和历史记录管理，实现不同类型实验任务的参数优化流程。

系统设计需要满足以下目标：

1. **实验领域解耦**：Agent核心逻辑不直接依赖某个具体实验工具。
2. **LLM与执行隔离**：LLM负责提出候选参数，程序负责校验和执行。
3. **统一实验接口**：不同实验通过统一描述和反馈结构接入系统。
4. **可靠执行**：非法参数不得直接进入实验执行环节。
5. **过程可追溯**：完整保存实验配置、Trial、Decision和执行日志。
6. **渐进式扩展**：先完成SVM实验闭环，再接入第二种异构实验。

## 二、总体架构

系统采用分层、模块化架构，分为四个逻辑层次。

### 2.1 用户交互与实验配置层

负责接收用户提交的实验描述文件，并提供实验执行和结果查看入口。

主要组成：

- Experiment Specification：实验描述文件。
- CLI：初期命令行交互入口。
- Result Interface：实验结果和优化报告展示。

当前阶段优先实现CLI，不将复杂Web前端作为核心研究内容。

### 2.2 Agent核心协调层

负责实验参数优化的核心决策与流程控制。

主要模块：

- Experiment Loader
- Parameter Space
- Optimizer Agent
- LLM Client
- Prompt Builder
- Parameter Validator
- Experiment Scheduler
- Feedback Analyzer
- Decision Explainer

该层不直接执行具体领域实验，而是通过Adapter调用实验执行能力。

### 2.3 实验适配与执行层

负责将统一实验描述和候选参数映射为具体实验工具的输入。

初期包括：

- sklearn Adapter：负责机器学习超参数优化实验。
- Second Domain Adapter：后续接入的第二领域实验适配器，具体类型待导师确认。

Adapter需要实现统一接口，并将具体实验工具的执行结果转换为标准化反馈。

### 2.4 数据与记录层

负责保存实验执行过程中的全部关键数据。

主要记录：

- Experiment Config：实验配置。
- Trial Records：每次实验的参数、指标、状态和执行信息。
- Decision Records：参数选择依据和事后解释。
- Execution Logs：模型调用、工具执行和异常日志。

初期可以使用结构化文件或轻量级数据库实现，具体存储方案以后续开发需求为准。

## 三、系统总体架构图

```mermaid
flowchart TB
    U["用户 / 研究者"]
    S["Experiment Specification"]
    CLI["CLI / 结果展示"]

    subgraph CORE["Agent核心协调层"]
        EL["Experiment Loader"]
        PS["Parameter Space"]
        AG["Optimizer Agent"]
        PB["Prompt Builder"]
        LC["LLM Client"]
        PV["Parameter Validator"]
        ES["Experiment Scheduler"]
        FA["Feedback Analyzer"]
        DE["Decision Explainer"]
    end

    subgraph ADAPTER["实验适配与执行层"]
        BA["Base Adapter Interface"]
        SA["sklearn Adapter"]
        A2["Second Domain Adapter"]
        TOOL1["SVM实验工具"]
        TOOL2["第二领域实验工具"]
    end

    subgraph DATA["数据与记录层"]
        ST["Storage"]
        TR["Trial Records"]
        DR["Decision Records"]
        LG["Execution Logs"]
    end

    U --> CLI
    CLI --> S
    S --> EL
    EL --> PS
    PS --> AG

    AG --> PB
    PB --> LC
    LC --> AG
    AG --> DE
    AG --> PV
    PV --> ES

    ES --> BA
    BA --> SA
    BA --> A2
    SA --> TOOL1
    A2 --> TOOL2

    TOOL1 --> FA
    TOOL2 --> FA
    FA --> AG

    AG --> ST
    FA --> ST
    DE --> ST
    ST --> TR
    ST --> DR
    ST --> LG
    ST --> CLI
```

说明：

- Agent负责控制优化流程。
- LLM Client负责模型调用。
- Validator负责候选参数的确定性校验。
- Scheduler负责实验执行调度。
- Adapter负责具体实验工具的适配。
- Feedback Analyzer负责标准化和分析实验反馈。
- Storage负责保存实验数据和决策记录。

## 四、核心模块职责设计

### 4.1 Experiment Loader

**职责：**

- 读取YAML或JSON格式的实验描述文件。
- 检查配置文件结构。
- 解析实验目标、参数空间、约束、评价指标和预算。
- 将配置转换为系统内部统一对象。

**输入：** Experiment Specification。

**输出：** 结构化Experiment对象。

**边界：** 负责配置解析，不直接执行实验。

### 4.2 Parameter Space

**职责：**

- 管理实验参数定义。
- 支持数值型、离散型和类别型参数。
- 保存参数取值范围和枚举选项。
- 提供参数空间信息供LLM和Validator使用。

**输入：** 实验配置中的参数定义。

**输出：** 结构化参数空间对象。

**边界：** 不负责决定下一轮最优参数。

### 4.3 Optimizer Agent

**职责：**

- 组织实验优化流程。
- 获取实验配置和历史Trial。
- 调用Prompt Builder构造决策上下文。
- 调用LLM Client获取候选参数。
- 将候选参数交给Validator。
- 根据校验结果决定后续操作。
- 协调Scheduler执行实验。
- 根据反馈进入下一轮迭代或终止。

**边界：** 负责流程协调，不直接训练模型或执行具体实验。

### 4.4 LLM Client

**职责：**

- 封装不同大语言模型的调用方式。
- 统一模型配置。
- 处理模型响应。
- 处理超时、网络错误和调用失败。
- 记录模型名称、版本和调用信息。

**输入：** Prompt及模型调用参数。

**输出：** LLM响应。

**边界：** 不负责实验状态管理和参数合法性判断。

### 4.5 Prompt Builder

**职责：**

- 组织实验目标和参数空间信息。
- 组织历史Trial及其评价指标。
- 明确候选参数输出格式。
- 提供必要的约束和决策要求。
- 控制历史上下文规模。

**输入：** Experiment、历史Trial和必要的系统指令。

**输出：** 结构化Prompt。

**边界：** 不直接调用模型，不自行决定候选参数。

### 4.6 Parameter Validator

**职责：**

- 检查候选参数是否完整。
- 检查参数类型。
- 检查数值范围。
- 检查类别选项是否合法。
- 检查参数之间的约束。
- 检查重复参数或不允许的配置。

**输入：** LLM生成的候选参数及Parameter Space。

**输出：** 校验结果、错误信息。

**边界：** 不能因为LLM生成的参数不合法，就擅自修改实验目标或参数空间。

### 4.7 Experiment Scheduler

**职责：**

- 管理Trial的执行流程。
- 根据配置选择对应Adapter。
- 管理实验预算。
- 管理执行状态。
- 处理实验超时和失败。
- 检查停止条件。

**输入：** 通过校验的候选参数。

**输出：** 实验执行结果及状态。

**边界：** 不让LLM直接控制任意程序执行。

### 4.8 Adapter

**职责：**

- 将统一参数转换为具体实验工具所需的输入。
- 调用具体实验工具。
- 获取实验评价指标。
- 将原始结果转换为统一反馈结构。
- 将执行异常转换为标准化错误反馈。

初期实现sklearn Adapter，后续根据第二实验类型新增对应Adapter。

**边界：** Adapter负责领域适配，不包含通用优化决策策略。

### 4.9 Feedback Analyzer

**职责：**

- 读取实验执行结果。
- 分析本轮结果与历史结果的差异。
- 提取必要的评价指标。
- 整理下一轮优化所需的历史反馈。
- 识别异常和指标变化。

**输入：** Experiment Feedback及历史Trial。

**输出：** 结构化反馈摘要。

**边界：** 不将单次实验观察直接解释为因果关系。

### 4.10 Decision Explainer

**职责：**

- 保存候选参数及选择策略。
- 记录参考的历史Trial ID。
- 保存选择理由、预期效果和不确定性。
- 实验结束后对比预期与实际结果。
- 保存事后解释。

**边界：** 解释必须基于真实实验记录，不依赖或声称获得LLM隐藏推理链。

### 4.11 Storage

**职责：**

- 保存实验配置。
- 保存成功和失败的Trial。
- 保存Decision Report。
- 保存模型调用和执行日志。
- 支持通过ID查询和追溯历史记录。

**边界：** 不负责优化决策，只负责数据持久化与查询。

## 五、核心业务流程

### 5.1 实验初始化

1. 用户提交Experiment Specification。
2. Experiment Loader读取配置。
3. Parameter Space解析参数定义。
4. 初始化实验状态。
5. 读取已有历史记录或创建新的实验记录。

### 5.2 候选参数生成

1. Optimizer Agent获取当前实验信息。
2. 读取历史Trial。
3. Prompt Builder组织实验上下文。
4. LLM Client调用模型。
5. LLM返回候选参数及结构化决策信息。
6. Optimizer Agent接收模型响应。

### 5.3 参数校验与实验执行

1. Optimizer Agent将候选参数提交给Parameter Validator。
2. Validator检查参数类型、范围、枚举和约束。
3. 校验失败时，返回具体错误信息。
4. Agent根据错误信息请求修正或终止本轮候选生成。
5. 校验通过后，Experiment Scheduler创建Trial。
6. Scheduler调用对应Adapter。
7. Adapter执行具体实验并返回结果。

### 5.4 反馈处理与下一轮优化

1. Adapter返回原始实验结果。
2. Feedback Analyzer标准化结果。
3. Storage保存Trial。
4. Decision Explainer记录本轮决策信息及结果。
5. Agent检查实验预算和停止条件。
6. 未达到停止条件时，读取最新历史反馈并开始下一轮。
7. 达到停止条件时，生成最终实验报告。

## 六、核心数据流与控制流

### 6.1 数据流

系统主要涉及以下数据：

| 数据                     | 产生模块                     | 使用模块                  |
| ------------------------ | ---------------------------- | ------------------------- |
| Experiment Specification | 用户                         | Experiment Loader         |
| Experiment Object        | Experiment Loader            | Agent、Parameter Space    |
| Parameter Space          | Parameter Space              | Prompt Builder、Validator |
| Candidate Parameters     | LLM Client                   | Validator                 |
| Validated Parameters     | Validator                    | Scheduler                 |
| Raw Experiment Result    | Adapter                      | Feedback Analyzer         |
| Experiment Feedback      | Feedback Analyzer            | Agent、Storage            |
| Trial Record             | Scheduler、Feedback Analyzer | Agent、Storage            |
| Decision Report          | Decision Explainer           | Storage、用户             |
| Execution Logs           | 各执行模块                   | Storage                   |

### 6.2 控制流

系统的主要控制权由Optimizer Agent和Experiment Scheduler共同管理。

- Optimizer Agent负责控制优化迭代。
- Validator负责控制候选参数是否允许进入执行环节。
- Scheduler负责控制Trial的创建、执行和停止。
- Adapter负责执行具体实验，但不能自行改变全局优化策略。
- Feedback Analyzer负责整理反馈，不直接决定是否继续运行。
- 最终停止条件由Scheduler根据预算及实验配置进行判断。

## 七、异常处理与可靠性设计

系统需要考虑以下异常：

| 异常类型         | 处理方式                                 |
| ---------------- | ---------------------------------------- |
| 实验配置格式错误 | Loader拒绝加载并返回错误信息             |
| LLM调用失败      | 记录异常，按配置有限重试或终止           |
| LLM输出格式错误  | Parser解析失败，要求重新生成或终止       |
| 参数超出范围     | Validator拒绝执行并返回校验错误          |
| 参数组合不合法   | Validator拒绝执行                        |
| 实验执行失败     | 保存失败Trial和错误信息                  |
| 实验执行超时     | Scheduler终止或标记超时                  |
| 存储失败         | 记录错误，避免将未持久化结果视为成功完成 |
| 预算耗尽         | Scheduler停止新Trial创建                 |

可靠性设计遵循以下原则：

1. 未经过参数校验的候选参数不得执行。
2. 每次Trial都必须有唯一标识。
3. 成功和失败的Trial都需要保存。
4. 重试次数应受到限制。
5. 预算管理应由程序控制，而不是依赖LLM自行遵守。
6. 模型输出、参数和评价结果必须保持可追溯。

## 八、系统接口设计原则

系统模块之间采用明确的输入输出接口。

### 8.1 Experiment Loader接口

输入：实验描述文件。

输出：Experiment对象。

### 8.2 Optimizer Agent接口

输入：Experiment对象、历史Trial。

输出：候选参数、Decision信息及流程状态。

### 8.3 Parameter Validator接口

输入：候选参数、参数空间。

输出：校验状态和错误信息。

### 8.4 Adapter接口

输入：实验配置、候选参数及执行上下文。

输出：标准化Experiment Feedback。

### 8.5 Storage接口

提供Experiment、Trial、Decision和日志的保存与查询能力。

具体字段、Schema和数据类型将在Issue #4中进一步定义，本文件不提前冻结底层数据结构。

## 九、架构设计边界与扩展原则

1. 系统初期采用单Agent模块化架构，不引入复杂多Agent协作。
2. LLM仅负责候选参数建议，不拥有直接执行任意代码的权限。
3. Agent核心不依赖具体实验工具。
4. 新增实验类型时，优先通过新增Adapter完成接入。
5. 第二领域实验类型尚未确定，不作为当前系统开发的阻塞条件。
6. 初期优先实现SVM超参数优化的完整闭环。
7. 优先保证实验数据记录准确，再扩展复杂可视化功能。
8. 系统需要保留模型版本、提示词版本、随机种子和实验配置等复现信息。