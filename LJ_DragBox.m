//
//  LJ_DragBox.m
//  BBCar
//
//  Created by 进击之蝗 on 2018/11/28.
//  Copyright © 2018年 进击之蝗. All rights reserved.
//

#import "LJ_DragBox.h"

@implementation LJ_DragBox
static LJ_DragBox* _instance = nil;
+(instancetype) shareInstance
{
    static dispatch_once_t onceToken ;
    dispatch_once(&onceToken, ^{
        _instance = [[self alloc] init] ;
    }) ;
    
    return _instance ;
}
-(id)setupWithFatherView:(UIView*)fatherView
              DragViewZoom:(double)zoom
           ListViewArray:(NSArray*)listViewArray
                 DropBlock:(DropBlock)dropBlock{
    _fatherView = fatherView;
    if (zoom) {
        _dragViewZoomMultiple = zoom;
    }
    
    self.dropBlock = dropBlock;
    
    
    double pointX = 0;
    double pointY = 0;
    double listViewW =0;
    double listViewH =0;
    _viewList = listViewArray;
    _listView = [[UIView alloc]initWithFrame:CGRectZero];
    for (UIView* view in listViewArray) {
        
        [view setMj_x:pointX];
        [view setMj_y:pointY];
        
        [view.layer setMasksToBounds:NO];
        view.layer.shadowColor = [UIColor blackColor].CGColor;
        [view.layer setShadowOffset:CGSizeMake(1, 4)];
        view.layer.shadowOpacity = 0.5;
        
        [_listView addSubview:view];
        
        if (view.bounds.size.width>listViewW) {
            listViewW += view.bounds.size.width;
            
        }
        pointY += view.bounds.size.height + 20;
        
        NSLog(@"\n%f,%f,%f,%f",view.frame.origin.x,view.frame.origin.y,view.bounds.size.width,view.bounds.size.height);
    }
    [_listView setMj_h:pointY];
    [_listView setMj_w:screen_width];
    return self;
}

-(void)addDragView:(UIView*)dragView Tag:(NSInteger)tag{
    //长按
    UILongPressGestureRecognizer* longPass = [[UILongPressGestureRecognizer alloc]initWithTarget:self action:@selector(longPressAction:)];
    
    dragView.tag = tag;
    
    [dragView addGestureRecognizer:longPass];
}

- (void)longPressAction:(UILongPressGestureRecognizer *)longPress{
    
    
    switch (longPress.state) {
        case UIGestureRecognizerStateBegan: {
            
            
            [_listView setMj_y:screen_height/2-_listView.bounds.size.height/2];
            [_listView setMj_x:20];
            

            [_fatherView addSubview:_listView];
            
            double delay = 0;
            for (UIView* view in _viewList) {
                [self shakeView:view Delay:delay];
                delay+=0.03;
            }
            _moveImg = [BBGPublicTools makeImageWithView:longPress.view withSize:longPress.view.bounds.size];
            _moveV = [[UIImageView alloc]initWithImage:_moveImg];
            _moveV.transform = CGAffineTransformMakeScale(_dragViewZoomMultiple, _dragViewZoomMultiple);
            [_moveV.layer setMasksToBounds:NO];
            _moveV.layer.shadowColor = [UIColor blackColor].CGColor;
            [_moveV.layer setShadowOffset:CGSizeMake(1, 4)];
            _moveV.layer.shadowOpacity = 0.5;
            
            [_fatherView addSubview:_moveV];
            
            _moveV.center= [longPress locationInView:_fatherView];
            [_fatherView bringSubviewToFront:_moveV];
            [self duanZhen];
            
        }
            break;
        case UIGestureRecognizerStateChanged: {
            //在移动过程中，使cell的中心与移动的位置相同。
            _moveV.center= [longPress locationInView:_fatherView];
            CGPoint inListViewPoint = [_fatherView convertPoint:_moveV.center toView:_listView];
            NSLog(@"\n%f/%f,%f/%f",_moveV.center.x,_moveV.center.y,inListViewPoint.x,inListViewPoint.y);
            for (UIView* view in _viewList) {
                if (CGRectContainsPoint(view.frame, inListViewPoint)) {
                    [UIView animateWithDuration:0.2 animations:^{
                        if (_dockZoomMultiple) {
                            view.transform = CGAffineTransformMakeScale(_dockZoomMultiple, _dockZoomMultiple);
                        }else{
                            view.transform = CGAffineTransformMakeScale(2, 2);
                        }
                        [view setMj_x:view.bounds.size.width/3];
                    }];
                }else{
                    [UIView animateWithDuration:0.2 animations:^{
                        view.transform = CGAffineTransformIdentity;
                        [view setMj_x:0];
                    }];
                    
                }
            }
            
        }
            break;
            
            
        case UIGestureRecognizerStateEnded: {
            //如果没有改变，直接返回原始位置
            CGPoint inListViewPoint = [_fatherView convertPoint:_moveV.center toView:_listView];
            for (UIView* view in _viewList) {
                if (CGRectContainsPoint(view.frame, inListViewPoint)) {
                    NSLog(@"%ld",longPress.view.tag);
                    if (self.dropBlock) {
                        self.dropBlock(longPress.view,view);
                    }
                }
            }
            if (_moveV) {
                [_moveV removeFromSuperview];
                _moveV = nil;
                for (UIView* view in _viewList) {
                [UIView animateWithDuration:0.2 animations:^{
                    view.transform = CGAffineTransformIdentity;
                }completion:^(BOOL finished) {
                    [_listView removeFromSuperview];
                }];
                }
            }
            
        }
            break;
        default:
            break;
    }
}

///抖动动画
-(void)shakeView:(UIView*)viewToShake Delay:(double)delay{
    CGFloat t =2.0;
    CGAffineTransform translateRight =CGAffineTransformTranslate(CGAffineTransformIdentity, t,2.0);
    CGAffineTransform translateLeft =CGAffineTransformTranslate(CGAffineTransformIdentity,-t,-2.0);
    
    viewToShake.transform = translateLeft;
    
    [UIView animateWithDuration:0.07 delay:delay options:UIViewAnimationOptionAutoreverse|UIViewAnimationOptionRepeat animations:^{
        [UIView setAnimationRepeatCount:2.0];
        viewToShake.transform = translateRight;
    } completion:^(BOOL finished){
        if(finished){
            [UIView animateWithDuration:0.05 delay:0.0 options:UIViewAnimationOptionBeginFromCurrentState animations:^{
                viewToShake.transform =CGAffineTransformIdentity;
            } completion:NULL];
        }
    }];
}

///短震
-(void)duanZhen{
    if (@available(iOS 10.0, *)) {
        UIImpactFeedbackGenerator *generator = [[UIImpactFeedbackGenerator alloc] initWithStyle: UIImpactFeedbackStyleLight];
        [generator prepare];
        [generator impactOccurred];
    }else{
        
    }
}

@end
