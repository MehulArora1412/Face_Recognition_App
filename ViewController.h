//
//  ViewController.h
//  MobileFaceNet-iOS
//
//  Created by 周文鹏 on 2019/10/30.
//  Copyright © 2019 周文鹏. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "MTCNN.h"
#import "FaceAntiSpoofing.h"
#import "MobileFaceNet.h"

@interface ViewController : UIViewController <UIImagePickerControllerDelegate, UINavigationControllerDelegate>

@property (strong, nonatomic) MobileFaceNet *mfn;
@property (strong, nonatomic) FaceAntiSpoofing *fas;
@property (strong, nonatomic) MTCNN *mtcnn;

@property (weak, nonatomic) IBOutlet UIImageView *faceView;
@property (weak, nonatomic) IBOutlet UILabel *resultLabel;
@property (weak, nonatomic) IBOutlet UIButton *but_EntInf;
@property (weak, nonatomic) IBOutlet UIButton *but_HumnFaRec;
@property (weak, nonatomic) IBOutlet UIButton *but_PhotoEntInf;
@property (weak, nonatomic) IBOutlet UIButton *but_PhotoHumnFaRec;

@property (strong, nonatomic) UIImage *inputImage;

- (void)setText:(int)time laplace:(int)laplace score:(float)score compare:(float)compare;

@end

