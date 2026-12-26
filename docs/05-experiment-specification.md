# Experiment Specification：统一实验描述规范

> **文档用途**：定义实验参数优化系统使用的统一实验描述文件规范，为 Experiment Loader、Parameter Validator、Experiment Scheduler 和 Adapter 提供配置依据。
> **对应 Issue**：#4 — 定义 Experiment Specification
> **当前状态**：设计阶段，待评审冻结
> **版本**：v1.0-draft

## 1. 设计目标

Experiment Specification 用于描述一个可由系统管理和执行的实验参数优化任务。

本规范希望解决的问题是：不同领域的实验在具体参数、执行工具和评价方式上存在差异，但它们都需要描述实验目标、参数空间、约束、执行方式、评价指标和资源预算。

因此，本系统采用统一的实验描述结构，将领域差异尽可能限制在参数定义和 Adapter 配置中，使 Agent 核心流程不必依赖具体实验领域。

本规范遵循以下原则：

1. **结构统一**：不同实验使用相同的顶层字段组织信息。
2. **领域解耦**：实验参数和执行工具可以根据领域扩展。
3. **明确约束**：参数类型、范围、类别和约束必须能够被程序检查。
4. **可评价**：必须明确优化目标和评价指标。
5. **可控执行**：必须描述执行工具和实验预算。
6. **可复现**：为随机种子、数据集、实验协议和执行环境预留描述能力。
7. **渐进实现**：第一阶段优先支持 SVM 超参数优化，不要求一次实现所有可能的实验类型。

## 2. 总体结构

统一实验描述模型：

[
E=(G,P,C,T,M,B)
]

其中：

- (G)：实验目标（Goal）
- (P)：参数空间（Parameters）
- (C)：参数约束（Constraints）
- (T)：执行工具（Tool）
- (M)：评价指标（Metrics）
- (B)：实验预算（Budget）

在文件结构中，进一步补充实验元信息、数据集信息和实验协议。

建议采用 YAML 作为实验描述文件格式，便于人工阅读、编辑和版本管理。

## 3. 顶层字段定义

| 字段            | 类型   | 必需 | 说明                 |
| --------------- | ------ | ---- | -------------------- |
| schema_version  | string | 是   | Schema 版本          |
| experiment_id   | string | 是   | 实验唯一标识         |
| name            | string | 是   | 实验名称             |
| description     | string | 是   | 实验任务说明         |
| objective       | object | 是   | 优化目标             |
| parameters      | array  | 是   | 参数空间             |
| constraints     | array  | 否   | 参数约束             |
| dataset         | object | 否   | 数据集或实验材料描述 |
| evaluation      | object | 是   | 评价指标和评价协议   |
| execution       | object | 是   | 执行工具及其配置     |
| budget          | object | 是   | 实验资源预算         |
| reproducibility | object | 否   | 可复现性配置         |

其中，`constraints` 可以为空数组；`dataset` 和 `reproducibility` 的具体要求由实验类型决定。

## 4. 核心字段设计

### 4.1 Objective：实验目标

用于描述系统希望优化的目标。

| 字段        | 类型   | 必需 | 说明                 |
| ----------- | ------ | ---- | -------------------- |
| metric      | string | 是   | 主要优化指标名称     |
| direction   | string | 是   | maximize 或 minimize |
| description | string | 否   | 目标补充说明         |

示例：

```
objective:
  metric: accuracy
  direction: maximize
  description: Maximize cross-validation accuracy
```

约束：

- `metric` 必须能够在 `evaluation` 中找到对应定义。
- `direction` 只允许 `maximize` 或 `minimize`。
- 系统不能允许 LLM 自行修改实验目标或优化方向。

### 4.2 Parameters：参数空间

用于描述实验中允许被优化的参数。

每个参数包含：

| 字段        | 类型   | 必需     | 说明             |
| ----------- | ------ | -------- | ---------------- |
| name        | string | 是       | 参数名称         |
| type        | string | 是       | 参数类型         |
| description | string | 否       | 参数含义         |
| default     | any    | 否       | 默认值           |
| min         | number | 条件必需 | 数值型参数下界   |
| max         | number | 条件必需 | 数值型参数上界   |
| choices     | array  | 条件必需 | 类别型参数可选值 |
| scale       | string | 否       | 数值采样尺度     |
| active_if   | object | 否       | 参数生效条件     |

第一阶段支持以下参数类型：

| 类型        | 含义     | 示例        |
| ----------- | -------- | ----------- |
| float       | 浮点数   | 0.01        |
| integer     | 整数     | 10          |
| categorical | 离散类别 | linear、rbf |
| boolean     | 布尔值   | true、false |

数值型参数：

- 必须定义 `min` 和 `max`。
- `min` 不得大于 `max`。
- `scale` 可为 `linear` 或 `log`。
- 如果使用 `log`，参数范围必须为正数。

类别型参数：

- 必须定义 `choices`。
- 候选值不能为空。
- 参数取值必须属于定义的候选集合。

条件参数：

- 使用 `active_if` 描述参数生效条件。
- 当条件不满足时，该参数不应被要求提供。
- 第一阶段可以先完成基础结构设计，暂不要求实现复杂的条件表达式。

### 4.3 Constraints：参数约束

用于描述多个参数之间或参数自身的限制。

例如：

- 参数组合不能违反实验规则。
- 某个参数只在特定类别取值下生效。
- 某些参数之间需要满足特定关系。

初始设计：

```
constraints: []
```

后续可根据实际需求扩展为结构化约束对象。

约束应当能够由程序进行确定性检查，不应仅依赖 LLM 判断参数是否合法。

### 4.4 Dataset：数据集或实验材料

用于描述实验所依赖的数据来源和版本信息。

建议字段：

| 字段        | 类型   | 必需 | 说明       |
| ----------- | ------ | ---- | ---------- |
| name        | string | 否   | 数据集名称 |
| source      | string | 否   | 数据来源   |
| version     | string | 否   | 数据版本   |
| description | string | 否   | 数据说明   |

第一阶段主要用于记录机器学习数据集信息。

对于不依赖传统数据集的实验，允许该字段采用领域扩展形式，不强制要求所有实验具有相同的数据集字段。

### 4.5 Evaluation：评价指标

用于定义实验执行后需要返回和分析的指标。

建议字段：

| 字段              | 类型   | 必需 | 说明         |
| ----------------- | ------ | ---- | ------------ |
| primary_metric    | string | 是   | 主要评价指标 |
| secondary_metrics | array  | 否   | 辅助评价指标 |
| protocol          | object | 否   | 评价协议     |

其中：

- `primary_metric` 应与 `objective.metric` 一致。
- `secondary_metrics` 用于记录其他评价维度。
- `protocol` 用于描述交叉验证、数据划分、重复次数等实验评价方式。

评价协议的具体字段应允许领域扩展，避免将机器学习专用字段强加给其他领域。

### 4.6 Execution：执行工具

用于指定实验由哪个 Adapter 和执行工具完成。

建议字段：

| 字段            | 类型    | 必需 | 说明             |
| --------------- | ------- | ---- | ---------------- |
| adapter         | string  | 是   | Adapter 标识     |
| config          | object  | 否   | Adapter 专属配置 |
| timeout_seconds | integer | 否   | 单次执行超时时间 |

示例：

```
execution:
  adapter: sklearn
  config: {}
  timeout_seconds: 300
```

设计原则：

- `adapter` 用于确定具体实验执行模块。
- `config` 用于保存领域相关配置。
- 通用 Agent 不直接依赖具体实验工具的内部参数。
- Adapter 负责将统一参数转换为具体工具的输入，并将结果转换为统一反馈。

### 4.7 Budget：实验预算

用于限制实验执行消耗。

建议字段：

| 字段                 | 类型    | 必需 | 说明              |
| -------------------- | ------- | ---- | ----------------- |
| max_trials           | integer | 是   | 最大 Trial 数量   |
| max_duration_seconds | integer | 否   | 最大总运行时间    |
| max_llm_calls        | integer | 否   | 最大 LLM 调用次数 |

其中，`max_trials` 是第一阶段必须支持的预算约束。

预算由程序控制，不能由 LLM 自行扩大。

需要注意：Trial 数量、LLM 调用次数和实际执行时间是不同的资源维度，不能混为一谈。

### 4.8 Reproducibility：可复现性配置

用于描述影响实验复现的因素。

建议字段：

| 字段             | 类型    | 必需 | 说明         |
| ---------------- | ------- | ---- | ------------ |
| random_seed      | integer | 否   | 随机种子     |
| environment      | object  | 否   | 运行环境信息 |
| protocol_version | string  | 否   | 实验协议版本 |

第一阶段应支持记录随机种子。

数据集版本、软件依赖、交叉验证配置等信息应尽可能保留，以便后续复现实验结果。

## 5. 第一实验配置示例：SVM 超参数优化

以下配置用于展示 Schema 的使用方式。参数范围、交叉验证协议和预算属于开发阶段的示例值，不代表正式实验协议已经冻结。

```yaml
schema_version: "1.0"

experiment_id: svm_optimization
name: SVM Hyperparameter Optimization
description: Optimize SVM classification performance on the Wisconsin Breast Cancer Dataset.

objective:
  metric: accuracy
  direction: maximize
  description: Maximize cross-validation accuracy.

parameters:
  - name: C
    type: float
    description: Regularization parameter.
    min: 0.01
    max: 100
    scale: log

  - name: gamma
    type: float
    description: Kernel coefficient.
    min: 0.0001
    max: 10
    scale: log
    active_if:
      kernel:
        in: [rbf, poly]

  - name: kernel
    type: categorical
    description: Kernel type.
    choices:
      - linear
      - rbf
      - poly

constraints: []

dataset:
  name: Wisconsin Breast Cancer Dataset
  source: scikit-learn
  description: Breast cancer classification dataset.

evaluation:
  primary_metric: accuracy
  secondary_metrics:
    - f1
    - precision
    - recall
  protocol:
    type: cross_validation

execution:
  adapter: sklearn
  config: {}
  timeout_seconds: 300

budget:
  max_trials: 30

reproducibility:
  random_seed: 42
```

说明：

1. `C`、`gamma` 和 `kernel` 对应当前 SVM 实验的主要优化参数。
2. `gamma` 的条件配置用于表达其在不同 kernel 下的适用情况。
3. `accuracy` 是主要优化指标，F1、Precision 和 Recall 是辅助指标。
4. `adapter: sklearn` 表示由 sklearn Adapter 执行实验。
5. `max_trials: 30` 仅作为开发阶段示例预算。
6. 正式参数范围、交叉验证策略、随机种子控制和预算应在预实验后确定。

## 6. Schema 校验规则

正式实现 Loader 和 Validator 时，应至少检查以下内容：

### 6.1 基础结构检查

- 必需字段是否存在。
- 字段类型是否正确。
- `experiment_id` 是否有效。
- `schema_version` 是否受支持。

### 6.2 参数空间检查

- 参数名称是否重复。
- 参数类型是否受支持。
- 数值范围是否合法。
- 类别候选值是否为空。
- 默认值是否符合参数定义。
- 条件参数引用的条件是否有效。

### 6.3 目标和指标检查

- 主要优化指标是否存在。
- 优化方向是否合法。
- `objective.metric` 是否与 `evaluation.primary_metric` 一致。
- 辅助指标是否存在重复定义。

### 6.4 执行和预算检查

- Adapter 是否已注册。
- 预算是否为正数。
- 超时时间是否合法。
- 领域配置是否符合对应 Adapter 的要求。

注意：Schema 负责定义规则，具体校验逻辑由后续 Parameter Validator 实现。

## 7. 版本管理与扩展原则

为避免后续开发过程中配置格式发生不可追踪的变化，Schema 应包含版本字段。

初步约定：

- `schema_version` 表示实验描述规范版本。
- 非兼容性字段变化需要考虑版本升级。
- 领域特有配置放在对应的扩展对象中。
- 新增字段应尽量保持向后兼容。
- 不允许领域 Adapter 随意修改通用字段含义。

第二种实验接入时，应优先通过扩展参数、评价协议和 Adapter 配置完成适配，而不是修改 Agent 核心流程。

## 8. 与系统模块的关系

| 系统模块             | 与 Schema 的关系                             |
| -------------------- | -------------------------------------------- |
| Experiment Loader    | 读取并解析实验描述文件                       |
| Parameter Space      | 根据参数定义构建参数空间                     |
| Parameter Validator  | 根据参数类型、范围和约束检查候选参数         |
| Optimizer Agent      | 将实验目标、参数空间和历史反馈组织为模型输入 |
| Experiment Scheduler | 根据执行配置和预算协调实验执行               |
| Adapter              | 根据 adapter 标识加载对应实验执行工具        |
| Feedback Analyzer    | 根据评价指标分析实验结果                     |
| Storage              | 保存实验配置及其版本信息                     |