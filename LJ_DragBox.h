//
//  LJ_DragBox.h
//  BBCar
//
//  Created by 进击之蝗 on 2018/11/28.
//  Copyright © 2018年 进击之蝗. All rights reserved.
//

#import <Foundation/Foundation.h>
typedef void (^DropBlock) (UIView* dragView,UIView* dropView);
@interface LJ_DragBox : NSObject
@property (nonatomic,strong)UIImage* moveImg;
@property (nonatomic,strong)UIImageView* moveV;
@property (nonatomic,strong)UIImageView* shareImgV;
@property (nonatomic,strong)UIView* listView;
@property (nonatomic,strong)NSArray* viewList;
@property (nonatomic,strong)UIView* fatherView;//父视窗self.view ,tableView这些就是你在哪个窗口上拖拽
@property (nonatomic,strong)UIView* dragView;//被操作的视图View,比如cell,或者某个imageView
@property (nonatomic,assign)double dragViewZoomMultiple;//被拖拽视图缩放比率
@property (nonatomic,assign)double dockZoomMultiple;//选中的dock缩放比率
- (void)longPressAction:(UILongPressGestureRecognizer *)longPress;
@property (nonatomic,copy)DropBlock dropBlock;
+(instancetype) shareInstance;
-(id)setupWithFatherView:(UIView*)fatherView
            DragViewZoom:(double)zoom
           ListViewArray:(NSArray*)listViewArray
               DropBlock:(DropBlock)dropBlock;
-(void)addDragView:(UIView*)dragView Tag:(NSInteger)tag;
@end
