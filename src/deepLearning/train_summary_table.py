import argparse
import warnings
import os
import gc
import sys
import numpy
import torch
import torch.nn as nn
import segmentation_models_pytorch as smp
import torch_utils as utils
import setproctitle


from torch_utils import *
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
        model = smp.Linknet(BACKBONE, classes=classes, encoder_weights='imagenet' ,activation=activation, encoder_depth=4)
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
    
    print(model)
    return model

if __name__ == "__main__":

    ### Parse arguments
    parser = argparse.ArgumentParser()
    args = add_args(parser)

	### Set the GPU on which training to be done
    #DEVICE = torch.device("cuda:" + str(args.device_num) if torch.cuda.is_available() else "cpu")
    DEVICE = torch.device("cuda:1" if torch.cuda.is_available() else "cpu")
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
    PATH = os.path.join(args.best_model_folder, args.best_model_name)        

    ### Define classes and activation function
    n_classes = 1 if len(CLASSES) == 1 else (len(CLASSES) + 1)  # case for binary and multiclass segmentation
    activation = 'sigmoid' if n_classes == 1 else 'softmax'		# in this case its sigmoid    

    ### Initialize and load best model for evaluation on GPU device
    best_model = create_model(args, n_classes, activation)

    # model summary
    print(best_model)
    # best_model.

    best_model = nn.DataParallel(best_model, device_ids=[0]) 
    checkpoint = torch.load(PATH, map_location=DEVICE)
    best_model.load_state_dict(checkpoint['model_state_dict'])
    best_model.eval()