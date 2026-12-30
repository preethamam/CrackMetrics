import argparse
import warnings
import os
import cv2
import gc
import sys
import numpy
import torch
import torch.nn as nn
import segmentation_models_pytorch as smp
import torch_utils as utils
import setproctitle


from torch_utils import *
from torchvision import transforms
from segmentation_models_pytorch.encoders import get_preprocessing_fn
from torchsummaryX import summary

numpy.set_printoptions(threshold=sys.maxsize)

def add_args(parser):

    """
    parser : argparse.ArgumentParser
    return a parser added with args required by fit
    """
    # Training settings

    parser.add_argument('--model', type=str, default='Linknet', metavar='N',
                        help='neural network used in training')

    parser.add_argument('--backbone', type=str, default='densenet169',
                        help='employ with backbone (default: xception)')

    parser.add_argument('--device_num', type=int, default=0,
                        help='gpu_server_num')
    
    parser.add_argument('--data_dir', type=str, default='./data/',
                        help='Directory of Dataset which contains Testing and Ground Truth sub folders')
     
    parser.add_argument('--best_model_folder', nargs='+', type=str, default='/media/preethamam/Utilities-SSD-1/Xtreme_Programming/Liu/project-dlcrack-2d/logs/6',
                        help='Best model folder absolute path')

    parser.add_argument('--best_model_name', type=str, default='best_model_iou_by_Liu.pth_175',
                        help='Best model file name')                        

    parser.add_argument('--image_folder', nargs='+', type=str, default='/media/preethamam/Utilities-HDD/OneDriveUbuntu/Team Work/Team DLCRACK/Codebase/CrackDenseLinkNet/MATLAB',
                        help='Image folder absolute path')

    parser.add_argument('--image_name', type=str, default='crackA_resize.png',
                        help='Image file name')

    parser.add_argument('--image_size', type=int, default=512,
                        help='Image size to be resized')

    parser.add_argument('--output_image_threshold', type=int, default=127,
                        help='Output binary image thresgold')

    parser.add_argument('--output_image_folder', nargs='+', type=str, default='/media/preethamam/Utilities-HDD/OneDriveUbuntu/Team Work/Team DLCRACK/Codebase/CrackDenseLinkNet/MATLAB',
                        help='Output image folder absolute path')

    parser.add_argument('--output_image_name', type=str, default='crackDenseLinknet_test.png',
                        help='Output image file name')
                        
    args = parser.parse_args()
    return args    

def create_model(args, classes, activation):
    model_name = args.model
    BACKBONE = args.backbone
    
    if model_name == 'Unet':
        logging.info('Creating Model: Unet; Backbone: {}'.format(BACKBONE))
        model = smp.Unet(BACKBONE, classes=classes, activation=activation)
    elif model_name == 'UnetPlusPlus':
        logging.info('Creating Model: UnetPlusPlus; Backbone: {}'.format(BACKBONE))
        model = smp.UnetPlusPlus(BACKBONE, classes=classes, activation=activation)
    elif model_name == 'Linknet':
        logging.info('Creating Model: Linknet; Backbone: {}'.format(BACKBONE))
        model = smp.Linknet(BACKBONE, classes=classes, encoder_weights='imagenet' ,activation=activation)
    elif model_name == 'FPN':
        logging.info('Creating Model: FPN; Backbone: {}'.format(BACKBONE))
        model = smp.FPN(BACKBONE, classes=classes, activation=activation)
    elif model_name == 'PSPNet':
        logging.info('Creating Model: PSPNet; Backbone: {}'.format(BACKBONE))
        model = smp.PSPNet(BACKBONE, classes=classes, activation=activation)
    elif model_name == 'PAN':
        logging.info('Creating Model: PAN; Backbone: {}'.format(BACKBONE))
        model = smp.PSPNet(BACKBONE, classes=classes, activation=activation)
    elif model_name == 'DeepLabV3':
        logging.info('Creating Model: DeepLabV3; Backbone: {}'.format(BACKBONE))
        model = smp.DeepLabV3(BACKBONE, classes=classes, activation=activation)
    elif model_name == 'DeepLabV3Plus':
        logging.info('Creating Model: DeepLabV3Plus; Backbone: {}'.format(BACKBONE))
        model = smp.DeepLabV3(BACKBONE, classes=classes, activation=activation)
    
    return model

if __name__ == "__main__":

    ### Parse arguments
    parser = argparse.ArgumentParser()
    args = add_args(parser)

	### Set the GPU on which training to be done
    #DEVICE = torch.device("cuda:" + str(args.device_num) if torch.cuda.is_available() else "cpu")
    DEVICE = torch.device("cuda:0" if torch.cuda.is_available() else "cpu")
    torch.cuda.set_device(DEVICE)

    ### Clear cache
    torch.cuda.empty_cache()
    gc.collect()    

    ### Ignore warnings
    warnings.simplefilter(action='ignore', category=FutureWarning)

    print(args)

    ### customize the process name
    str_process_name = args.model + '-' + args.backbone + '-test'
    setproctitle.setproctitle(str_process_name)
	
	### We have only one class - crack - binary segmentation problem [0 - no crack, 1 - crack]
    CLASSES = ['crack']

    ### Loss
    loss = utils.DiceFocalLoss()

	### Choose metrics
    metrics = [smp.utils.metrics.IoU(threshold=0.5), smp.utils.metrics.Fscore(threshold=0.5)]
    
    ### Load saved checkpoint
    #PATH = os.path.join('./logs/6/', args.model, args.backbone, 'best_model_iou.pth_186')
    PATH = os.path.join(' '.join(args.best_model_folder), args.best_model_name)        
    # PATH = os.path.join('./','best_model_iou.pth')

    ### Define classes and activation function
    n_classes = 1 if len(CLASSES) == 1 else (len(CLASSES) + 1)  # case for binary and multiclass segmentation
    activation = 'sigmoid' if n_classes == 1 else 'softmax'		# in this case its sigmoid    

    ### Initialize and load best model for evaluation on GPU device
    best_model = create_model(args, n_classes, activation)
    best_model.cuda()

    # model summary
    # print(best_model)

    # best_model = nn.DataParallel(best_model, device_ids=[0]) 
    checkpoint = torch.load(PATH, map_location=DEVICE)
    best_model.load_state_dict(checkpoint['model_state_dict'])
    best_model.eval()

    # Prepare image for the network
    image = cv2.imread(os.path.join(' '.join(args.image_folder), args.image_name))
    img_size = args.image_size

    scale_h = img_size / image.shape[0]
    scale_w = img_size / image.shape[1]
    
    img = cv2.resize(image, dsize=(img_size, img_size), fx=scale_h, fy=scale_w)
    
    # Transforms for image
    preprocess_input = get_preprocessing_fn(args.backbone, pretrained='imagenet')
    preprocessing = get_preprocessing(preprocess_input)
    img = preprocessing(image=img)['image']
    img = torch.from_numpy(img).permute(2,0,1).float()

    # # unsqueeze provides the batch dimension
    img_tensor = img.to(DEVICE).unsqueeze(0)

    ### Run inference on single image
    output = best_model.predict(img_tensor)
    # output = best_model.forward(img_tensor)

    # Align dimensions to binarize the output since I had only 1 class
    output =(output.permute(0,2,3,1).detach().cpu().numpy())
    
    # the output pixel intensities will be 0 for background and 1 for foreground class predicted
    # you can get it in binary mask format as such incase you need it
    pred_mask = output[..., 0].squeeze() * 255

    ### Save predicted image and ground truth in respective directories
    threshold  = args.output_image_threshold
    pred_final = cv2.resize(pred_mask, dsize=(image.shape[1], image.shape[0]))

    pred_final[pred_final <= threshold] = 0
    pred_final[pred_final > threshold] = 255

    # Save images
    cv2.imwrite(os.path.join(' '.join(args.output_image_folder), args.output_image_name), pred_final)
    cv2.imwrite(os.path.join(' '.join(args.output_image_folder), "w_" + args.output_image_name), 255 - pred_final)