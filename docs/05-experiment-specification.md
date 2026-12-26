# Experiment Specification（实验描述规范）

- **Document ID**: EXP-SPEC-001
- **Schema Version**: 1.0
- **Status**: Design Frozen
- **Scope**: Issue #4 — Define Experiment Specification

## 1. 设计目标

Experiment Specification 用于以统一、结构化的方式描述实验参数优化任务，使 Agent 核心能够在不理解具体领域实现细节的情况下，读取实验定义、生成参数候选、调用实验 Adapter，并接收标准化评价结果。

本规范主要解决以下问题：

1. 如何统一描述不同领域的实验优化任务？
2. 如何明确实验目标、参数空间、约束、评价协议、执行工具和预算？
3. 如何确保实验配置合法、可验证、可追溯？
4. 如何为未来跨领域 Adapter 和评价协议扩展预留空间？

统一实验描述抽象为：

[
E=(G,P,C,T,M,B)
]

其中：

- (G)：优化目标（Goal）
- (P)：参数空间（Parameter Space）
- (C)：约束（Constraints）
- (T)：执行工具（Tool / Adapter）
- (M)：评价指标与协议（Metrics）
- (B)：实验预算（Budget）

## 2. 设计原则

### 2.1 统一描述，领域执行隔离

Agent 核心只处理统一实验描述和标准化反馈，不直接依赖具体实验领域的实现。

具体领域的参数映射、实验执行和评价计算由 Adapter 负责。

### 2.2 配置与运行记录分离

Experiment Specification 描述实验应该如何运行，不保存实际 Trial 结果。

每次实验运行产生独立的运行记录，并关联对应的配置快照或配置哈希。

### 2.3 严格校验

核心 Schema 采用严格模式：

- 未定义字段直接报错。
- 必填字段缺失直接报错。
- 字段类型不匹配直接报错。
- 不自动修正错误配置。
- 不静默忽略未知字段。

`metadata` 和 Adapter 专属的 `execution.config` 是允许扩展的区域，但不得借此覆盖核心字段。

### 2.4 受控执行

配置文件只能指定系统已注册的 Adapter，不允许通过配置指定任意 Python 文件或执行任意代码。

LLM 负责提出候选参数，参数合法性由 Validator 确定性校验。

## 3. Schema 1.0 字段定义

### 3.1 顶层结构

| 字段            | 类型   | 必填 | 说明                    |
| --------------- | ------ | ---- | ----------------------- |
| schema_version  | string | 是   | Schema 版本，当前为 1.0 |
| experiment_id   | string | 是   | 实验唯一标识            |
| name            | string | 是   | 实验名称                |
| description     | string | 是   | 实验描述                |
| metadata        | object | 否   | 描述性元数据            |
| objective       | object | 是   | 优化目标                |
| parameters      | array  | 是   | 参数空间                |
| constraints     | array  | 是   | 第一版必须为空列表      |
| dataset         | object | 是   | 数据集及数据来源        |
| evaluation      | object | 是   | 评价指标和协议          |
| execution       | object | 是   | Adapter 执行配置        |
| budget          | object | 是   | 实验预算                |
| reproducibility | object | 是   | 可复现性配置            |

### 3.2 Schema 版本

`schema_version` 必须为字符串，当前版本为 `"1.0"`。

版本管理原则：

- 不兼容的字段结构或语义变更升级主版本。
- 兼容性扩展，例如增加可选字段，可以升级次版本。
- 系统不支持指定版本时拒绝加载，不进行猜测式兼容。

### 3.3 实验标识

`experiment_id` 和 `name` 分别承担机器标识和用户展示职责。

`experiment_id`：

- 必填。
- 使用小写字母、数字、下划线和连字符。
- 不允许空格和其他特殊字符。
- 在实际存储时检查是否与已有实验冲突。

`name`：

- 必填。
- 面向用户展示的可读名称。

### 3.4 描述与元数据

`description` 必填，用于说明实验目的、研究对象和实验内容。

`metadata` 可选，用于记录作者、创建时间、标签等辅助信息。

`metadata` 不参与参数生成、实验执行和结果评价，不允许覆盖核心字段。

## 4. 优化目标（Objective）

结构：

```
objective:
  metric: accuracy
  direction: maximize
  description: 最大化交叉验证准确率
```

字段说明：

| 字段        | 类型   | 必填 | 说明                 |
| ----------- | ------ | ---- | -------------------- |
| metric      | string | 是   | 主要优化指标名称     |
| direction   | string | 是   | maximize 或 minimize |
| description | string | 否   | 目标说明             |

约束：

1. 第一版只支持单目标优化。
2. `direction` 只允许 `maximize`、`minimize`。
3. `metric` 必须属于系统注册的指标集合。
4. `objective.metric` 必须与 `evaluation.primary_metric.name` 一致。
5. 辅助指标不参与候选参数的主要优劣排序。

第一版不实现 Pareto 最优解等多目标优化机制。

## 5. 参数空间（Parameters）

### 5.1 支持的参数类型

| 类型        | 含义     | 搜索空间    |
| ----------- | -------- | ----------- |
| float       | 浮点数   | min、max    |
| integer     | 整数     | min、max    |
| categorical | 离散类别 | choices     |
| boolean     | 布尔值   | true、false |

### 5.2 数值参数

`float` 和 `integer` 使用 `min`、`max` 定义取值范围。

规则：

1. `min` 和 `max` 必须存在。
2. 必须满足 `min <= max`。
3. 取值范围采用闭区间 `[min, max]`。
4. `integer` 的边界必须为整数。
5. 允许 `min == max`，表示固定参数。
6. `scale` 只允许 `linear` 和 `log`。
7. `scale` 默认为 `linear`。
8. `log` 只适用于数值参数，且取值范围必须为正数。
9. 浮点数计算可以进行精度处理，但最终候选值必须满足原始边界。

固定参数不参与独立搜索，但仍需出现在 Trial 参数集合中。

### 5.3 离散参数

`categorical` 使用 `choices` 定义合法取值。

规则：

- `choices` 必须存在且非空。
- 允许只有一个选项，用于表达固定参数。
- 候选值必须属于 `choices`。

### 5.4 布尔参数

`boolean` 只允许 `true` 和 `false` 两种取值。

第一版不需要额外定义布尔参数的数值范围。

### 5.5 默认值

`default` 为可选字段。

- 不设置默认值不影响参数合法性。
- 没有默认值的参数由优化器生成候选值。
- 设置默认值时，必须确保其符合参数类型和搜索空间。
- 默认值不代表优化器必须始终使用该值。

### 5.6 条件参数

使用 `active_if` 表达参数是否参与当前 Trial 的参数生成。

第一版仅支持：

- `equals`：等于指定值。
- `in`：属于指定集合。

示例：

```
active_if:
  parameter: kernel
  operator: in
  value:
    - rbf
    - poly
```

规则：

1. `parameter` 必须引用已定义的参数。
2. 引用值必须符合被引用参数的定义。
3. `equals` 接受单个比较值。
4. `in` 接受非空列表。
5. 条件不成立时，该参数不参与当前 Trial。
6. 条件成立时，该参数按照自身搜索空间生成候选值。
7. 不允许循环依赖。
8. 第一版不支持嵌套逻辑表达式或任意表达式。

### 5.7 参数描述

每个参数可以配置 `description`，用于说明参数含义和业务背景。

## 6. 约束（Constraints）

第一版保留顶层字段：

```
constraints: []
```

Schema 1.0 规定：

- `constraints` 必填。
- 第一版只允许空列表。
- 暂不实现跨参数约束及其执行引擎。
- 参数自身边界、类型和 `active_if` 仍然生效。

该限制仅针对 Schema 1.0，不代表统一实验框架永久不支持跨参数约束。

未来扩展时，需要明确约束类型、执行方式、校验规则和版本兼容策略。

## 7. 数据集（Dataset）

结构示例：

```
dataset:
  name: wisconsin_breast_cancer
  source: sklearn
  version: null
  description: Wisconsin Breast Cancer Diagnostic Dataset
```

字段说明：

| 字段        | 类型        | 必填 | 说明               |
| ----------- | ----------- | ---- | ------------------ |
| name        | string      | 是   | 数据集标识         |
| source      | string      | 是   | 数据来源或加载方式 |
| version     | string/null | 否   | 数据集版本         |
| description | string      | 否   | 数据集说明         |
| path        | string      | 否   | 受控的本地相对路径 |

规则：

1. `dataset` 整体必填。
2. `name`、`source` 必填。
3. `version`、`description` 可选。
4. `path` 用于需要外部文件的实验。
5. 相对路径以项目根目录为基准解析。
6. 禁止任意绝对路径和路径穿越。
7. 第一版不实现自动下载、远程文件系统和复杂资源管理。

当前 SVM 示例使用 sklearn 内置数据加载器，不需要外部文件路径。

## 8. 评价指标与协议（Evaluation）

### 8.1 指标注册机制

第一版只允许使用系统已注册的指标。

内置指标：

- `accuracy`
- `precision`
- `recall`
- `f1`

不允许在 YAML 中直接编写自定义指标函数。

指标注册信息应包含指标名称、计算方式及适用条件。具体计算由 Adapter 实现。

### 8.2 评价指标结构

示例：

```
evaluation:
  primary_metric:
    name: accuracy
  secondary_metrics:
    - name: f1
      average: binary
      pos_label: 1
    - name: precision
      average: binary
      pos_label: 1
    - name: recall
      average: binary
      pos_label: 1
```

规则：

1. `primary_metric` 必须存在。
2. `secondary_metrics` 可以为空。
3. 第一版只允许注册的四种指标。
4. `accuracy` 不需要额外的平均方式。
5. `precision`、`recall`、`f1` 支持：
   - `binary`
   - `macro`
   - `micro`
   - `weighted`
6. 使用 `binary` 时必须指定 `pos_label`。
7. 使用其他平均方式时不需要 `pos_label`。
8. 主要优化指标与 `objective.metric` 必须一致。

### 8.3 评价协议

第一版只注册 `cross_validation`：

```
protocol:
  type: cross_validation
  folds: 5
  scoring: accuracy
```

规则：

- `type` 必须为 `cross_validation`。
- `folds` 必须为大于等于 2 的整数。
- `scoring` 必须与 `objective.metric` 一致。
- 随机种子统一从 `reproducibility.random_seed` 获取。

这里的限制针对 Schema 1.0 当前实现，并不意味着统一框架只能处理交叉验证。

未来其他领域可以注册自己的评价协议，例如教育实验中的专家评分。新协议必须定义独立的配置结构、计算方式和结果标准化规则。

## 9. 执行配置（Execution）

结构：

```
execution:
  adapter: sklearn_svm
  timeout_seconds: 300
  config: {}
```

字段说明：

| 字段            | 类型    | 必填 | 说明                      |
| --------------- | ------- | ---- | ------------------------- |
| adapter         | string  | 是   | 已注册 Adapter 标识       |
| timeout_seconds | integer | 否   | 单个 Trial 的执行超时时间 |
| config          | object  | 否   | Adapter 专属配置          |

规则：

1. `adapter` 必须明确指定。
2. Adapter 必须在系统中注册。
3. `timeout_seconds` 如提供，必须为正整数。
4. `config` 只保存 Adapter 专属配置。
5. `config` 不得覆盖统一 Schema 的核心字段。
6. 不允许配置任意 Python 文件路径或执行任意代码。
7. LLM 不得绕过系统直接调用任意执行工具。

## 10. 实验预算（Budget）

结构：

```
budget:
  max_trials: 30
  max_duration_seconds: 3600
  max_llm_calls: 50
```

字段说明：

| 字段                 | 类型    | 必填 | 说明                  |
| -------------------- | ------- | ---- | --------------------- |
| max_trials           | integer | 是   | 最多启动的 Trial 数量 |
| max_duration_seconds | integer | 否   | 实验总时长上限        |
| max_llm_calls        | integer | 否   | LLM 调用次数上限      |

规则：

1. `max_trials` 必填。
2. 所有预算值必须为正整数。
3. 可选预算未配置时，该维度不设上限。
4. 任意一项预算达到上限，Scheduler 可以停止实验。
5. `max_trials` 统计已进入调度流程的 Trial，包括失败 Trial。
6. 预算数值由实验配置提供，但正式实验预算必须通过预实验确定。

示例中的数值仅用于开发验证，不代表正式实验协议。

## 11. 可复现性（Reproducibility）

结构：

```
reproducibility:
  random_seed: 42
  environment:
    python_version: "3.11"
    sklearn_version: "1.5.2"
  protocol_version: "1.0"
```

字段说明：

| 字段             | 类型         | 必填 | 说明               |
| ---------------- | ------------ | ---- | ------------------ |
| random_seed      | integer/null | 否   | 用户指定的随机种子 |
| environment      | object       | 否   | 运行环境信息       |
| protocol_version | string       | 否   | 实验协议版本       |

规则：

1. `random_seed` 可以为空。
2. 用户指定时使用指定值。
3. 用户未指定时由系统生成随机种子。
4. 无论哪种情况，实际使用的随机种子都必须写入运行记录。
5. 尽可能记录 Python 和关键依赖版本。
6. 不承诺跨操作系统、硬件和依赖版本的完全确定性复现。

配置中的随机种子与运行记录中的实际随机种子应当区分。

## 12. 失败处理与运行记录边界

### 12.1 Trial 失败处理

第一版不支持自动重试，不提供 `max_retries`。

需要区分：

- `validation_failed`：候选参数未通过参数校验。
- `execution_failed`：实验执行过程中发生异常。
- `timeout`：执行超过超时时间。
- `evaluation_failed`：实验执行完成，但评价指标计算失败。

规则：

1. 每个进入调度流程的 Trial 都必须留下记录。
2. 失败 Trial 不参与最优参数比较。
3. 记录失败状态、错误信息和执行耗时。
4. 是否继续后续 Trial 由 Scheduler 决定。
5. 配置加载失败不创建实验运行记录。

### 12.2 静态配置与运行时信息

静态配置包括：

- 实验标识、名称和描述。
- 参数空间与约束。
- 优化目标和评价协议。
- 数据集来源。
- Adapter 配置。
- 实验预算。
- 用户指定的随机种子。

运行时信息包括：

- `experiment_run_id`。
- 实际使用的随机种子。
- 实际开始时间和结束时间。
- Trial 参数、状态和评价结果。
- LLM 调用次数及实际消耗。
- 执行异常和日志。
- 最优参数及对应指标。

每次运行同一份配置都生成新的 `experiment_run_id`。

运行时信息单独保存，不回写原始 YAML。每次运行保存配置快照或配置内容哈希，以便追溯具体配置版本。

Trial Record 的完整字段结构由 Issue #9 负责，不在本 Issue 冻结。

## 13. 配置校验机制

第一版采用三级校验。

| 阶段       | 校验内容                                   | 失败处理     |
| ---------- | ------------------------------------------ | ------------ |
| 配置加载   | YAML 格式、Schema 版本、字段、类型、必填项 | 拒绝加载     |
| 参数校验   | 参数范围、类型、条件依赖                   | 拒绝候选参数 |
| 执行前检查 | Adapter 注册、数据集加载、执行配置         | 拒绝启动实验 |

补充规则：

- 错误信息应包含字段路径或 Trial 标识。
- 不自动修正错误配置。
- LLM 不能绕过 Validator。
- Trial 参数校验失败时保留失败记录，但不执行实验。
- 配置加载失败不创建实验运行记录。

## 14. 配置文件组织

第一版只支持 YAML。

规则：

1. 一个 YAML 文件描述一个实验定义。
2. 文件统一放在 `examples/experiments/`。
3. 文件名与 `experiment_id` 对应。
4. 开发示例和正式实验配置分开维护。
5. 不支持多个实验定义放在同一文件。
6. 不支持配置继承、模板引用和变量插值。

建议结构：

```
examples/
└── experiments/
    └── svm.yaml
```

## 15. 开发配置与正式实验配置

开发配置用于：

- 功能开发。
- 模块联调。
- 参数校验验证。
- Adapter 接口测试。
- 系统流程验证。

正式实验配置用于论文实验。

正式配置必须在预实验后确定：

- 参数搜索范围。
- 实验预算。
- 随机性控制策略。
- 评价协议。
- 统计分析方法。

本规范中的 SVM 示例属于开发验证配置，不是正式实验协议。

## 16. Schema 1.0 的实现边界

### 本 Issue 交付范围

- 定义统一实验配置结构。
- 定义字段类型、必填规则和合法取值。
- 定义参数空间及条件参数机制。
- 定义优化目标、评价指标和预算。
- 定义 Adapter 配置及安全边界。
- 提供 SVM YAML 开发示例。

### 不属于本 Issue 的工作

- 实现 Experiment Loader。
- 实现 Parameter Validator。
- 实现 SVM Adapter。
- 实现 Trial Record 完整结构。
- 实现数据库和持久化。
- 实现 LLM Agent。
- 实现数学教育实验 Adapter。
- 实现正式实验与统计分析。

这些内容交由后续 Issue 逐步实现。

## 17. 验收标准

Issue #4 完成时应满足：

- 文档完整定义 Schema 1.0。
- 所有核心字段具有类型和必填规则。
- 参数类型和搜索空间规则明确。
- 条件参数规则明确。
- 优化目标与主要评价指标保持一致。
- 评价指标和协议规则明确。
- 预算与失败处理规则明确。
- 静态配置与运行时信息边界明确。
- 严格校验和安全边界明确。
- SVM YAML 示例符合文档定义。
- 示例预算明确标记为开发验证预算。

**设计冻结说明**

Schema 1.0 是当前系统开发的第一版实验描述规范。后续扩展应以实际实验需求为依据，并通过明确的版本管理和兼容性检查完成。