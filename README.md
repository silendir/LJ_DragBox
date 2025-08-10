```markdown
# 基于 UIkit 的通用拖拽工具盒

一个基于 UIkit 的通用拖拽工具，支持将指定的 `cell` 拖拽至浮窗，实现类似迅雷下载的 UI 效果。

## 用法

通过以下方法进行初始化设置：

```objc
- (id)setupWithFatherView:(UIView *)fatherView      // 父视图
           DragViewZoom:(double)zoom                // 拖拽视图缩放比率
          ListViewArray:(NSArray *)listViewArray    // 可拖拽的视图数组
              DropBlock:(DropBlock)dropBlock;       // 拖拽释放后的回调
```

### 参数说明

| 参数 | 类型 | 说明 |
|------|------|------|
| `fatherView` | `UIView *` | 拖拽操作的父视图容器 |
| `zoom` | `double` | 拖拽时视图的缩放比例（例如：0.5 表示缩小为原大小的一半） |
| `listViewArray` | `NSArray *` | 包含可拖拽视图（如 cell）的数组 |
| `dropBlock` | `DropBlock` | 拖拽释放后触发的回调 block |

### 示例代码

```objc
LJ_DragBox *box = [[LJ_DragBox shareInstance] setupWithFatherView:self.view 
                                                   DragViewZoom:0.5 
                                                  ListViewArray:marr 
                                                      DropBlock:^(UIView *dragView, UIView *dropView) {
    
    // 在此处编写业务逻辑
    // 例如：处理拖拽释放后的数据交互、界面更新等
    
}];
```

> **提示**：只需一行代码实例化并配置，通过 `DropBlock` 编写拖拽完成后的业务逻辑。
```
