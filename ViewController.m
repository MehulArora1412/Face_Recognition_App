//
//  ViewController.m
//  MobileFaceNet-iOS
//
//  Created by 周文鹏 on 2019/10/30.
//  Copyright © 2019 周文鹏. All rights reserved.
//

#import "ViewController.h"
#import "Tools.h"
#import "VideoController.h"
#import <objc/runtime.h>

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.mtcnn = [[MTCNN alloc] init];
    self.fas = [[FaceAntiSpoofing alloc] init];
    self.mfn = [[MobileFaceNet alloc] init];
    
    // Add photo library buttons programmatically
    [self addPhotoLibraryButtons];
}

- (void)addPhotoLibraryButtons {
    // Create "Photo Entry" button
    UIButton *photoEntryBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [photoEntryBtn setTitle:@"Photo Entry" forState:UIControlStateNormal];
    [photoEntryBtn setTitleColor:[UIColor systemGreenColor] forState:UIControlStateNormal];
    photoEntryBtn.frame = CGRectMake(114, 448, 146, 30);
    [photoEntryBtn addTarget:self action:@selector(inputFaceFromPhoto:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:photoEntryBtn];
    
    // Create "Photo Recognition" button
    UIButton *photoRecBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [photoRecBtn setTitle:@"Photo Recognition" forState:UIControlStateNormal];
    [photoRecBtn setTitleColor:[UIColor systemGreenColor] forState:UIControlStateNormal];
    photoRecBtn.frame = CGRectMake(106.5, 505, 162, 30);
    [photoRecBtn addTarget:self action:@selector(compareFaceFromPhoto:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:photoRecBtn];
    
    // Store references
    self.but_PhotoEntInf = photoEntryBtn;
    self.but_PhotoHumnFaRec = photoRecBtn;
}

- (IBAction)inputFace:(id)sender {
    UIStoryboard *board = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
    VideoController *controller = [board instantiateViewControllerWithIdentifier:@"VideoController"];
    controller.type = 1;
    controller.viewController = self;
    [self presentViewController:controller animated:YES completion:^{
        
    }];
}

- (IBAction)compareFace:(id)sender {
    UIStoryboard *board = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
    VideoController *controller = [board instantiateViewControllerWithIdentifier:@"VideoController"];
    controller.type = 2;
    controller.viewController = self;
    [self presentViewController:controller animated:YES completion:^{
        
    }];
}

- (IBAction)inputFaceFromPhoto:(id)sender {
    [self showImagePickerForType:1];
}

- (IBAction)compareFaceFromPhoto:(id)sender {
    [self showImagePickerForType:2];
}

- (void)showImagePickerForType:(int)type {
    UIImagePickerController *picker = [[UIImagePickerController alloc] init];
    picker.delegate = self;
    picker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
    picker.allowsEditing = YES;
    
    // Store the type for use in delegate method
    objc_setAssociatedObject(picker, "type", @(type), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)processSelectedImage:(UIImage *)image forType:(int)type {
    CGImageRef imageRef = image.CGImage;
    size_t width = CGImageGetWidth(imageRef);
    size_t height = CGImageGetHeight(imageRef);
    
    NSArray<Box *> *boxes = [self.mtcnn detectFaces:image minFaceSize:(int)width / 5];
    if (boxes.count == 0) {
        self.resultLabel.text = @"No face detected in the selected image";
        return;
    }
    
    Box *box = boxes[0];
    [box toSquareShape];
    if ([box transboundW:(int)width H:(int)height]) {
        self.resultLabel.text = @"Face is too close to image edge";
        return;
    }
    
    UIImage *cropImage = [Tools cropImage:image toRect:box.transform2Rect];
    
    int laplace = [self.fas laplacian:cropImage];
    if (laplace < laplacian_threshold) {
        self.resultLabel.text = [NSString stringWithFormat:@"Image too blurry. Clarity score: %d", laplace];
        return;
    }
    
    float score = [self.fas antiSpoofing:cropImage];
    if (score > fas_threshold) {
        self.resultLabel.text = [NSString stringWithFormat:@"Possible spoof detected. Score: %f", score];
        return;
    }
    
    if (type == 1) {
        // Entry/Registration
        self.inputImage = cropImage;
        self.faceView.image = cropImage;
        self.resultLabel.text = @"Face registered successfully!";
    } else if (type == 2) {
        // Recognition/Comparison
        if (self.inputImage == nil) {
            self.resultLabel.text = @"Please register a face first using 'Entry Information'";
            return;
        }
        
        float compare = [self.mfn compare:self.inputImage with:cropImage];
        [self setText:1 laplace:laplace score:score compare:compare];
    }
}

#pragma mark - UIImagePickerControllerDelegate

- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<UIImagePickerControllerInfoKey,id> *)info {
    UIImage *selectedImage = info[UIImagePickerControllerEditedImage];
    if (!selectedImage) {
        selectedImage = info[UIImagePickerControllerOriginalImage];
    }
    
    NSNumber *typeNumber = objc_getAssociatedObject(picker, "type");
    int type = [typeNumber intValue];
    
    [picker dismissViewControllerAnimated:YES completion:^{
        [self processSelectedImage:selectedImage forType:type];
    }];
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:nil];
}

- (void)setText:(int)time laplace:(int)laplace score:(float)score compare:(float)compare {
   // NSString *text = [NSString stringWithFormat:@"Recognition number：%d\nClarity：%d\nLive body detection：%f", time, laplace, score];
    NSString *text = [NSString stringWithFormat:@""];
    if (compare > 0) {
        compare =compare * 100;
        if(compare>85)
        {
           // text = [text stringByAppendingFormat:@"\nis the same person：%.2f%%", compare];
            text = [text stringByAppendingFormat:@"\nis the same person：%s", "same"];
            _but_EntInf.hidden = true;
            _but_HumnFaRec.hidden  =true;
        }
        else
        {
         //   text = [text stringByAppendingFormat:@"\nis the same person：%.2f%%", compare];
            text = [text stringByAppendingFormat:@"\nis the same person：%s", "different"];
            _but_EntInf.hidden = true;
            _but_HumnFaRec.hidden  =true;
        }
        
       
    }
    //self.re
    self.resultLabel.text = text;
}

/**
 将mtcnn landmarks 画到图片上
 */
- (UIImage *)drawImage:(UIImage *)image withBox:(Box *)box {
    UIGraphicsBeginImageContext(CGSizeMake(CGImageGetWidth(image.CGImage), CGImageGetHeight(image.CGImage)));
    CGContextRef contextRef = UIGraphicsGetCurrentContext();
    [image drawAtPoint:CGPointMake(0, 0)];
    CGContextSetLineWidth(contextRef, 4);
    CGContextSetFillColorWithColor(contextRef, [[UIColor redColor] CGColor]);
    CGContextSetStrokeColorWithColor(contextRef, [[UIColor redColor] CGColor]);
    CGContextStrokeRect(contextRef, [box transform2Rect]);
    for (int i = 0; i < box.landmark.count; i++) {
        CGPoint point = [box.landmark[i] CGPointValue];
        CGContextAddArc(contextRef, point.x, point.y, 1, 0, 2*M_PI, 0);
        CGContextDrawPath(contextRef, kCGPathStroke);
    }
    UIImage *imageDrawed = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return imageDrawed;
}

@end
