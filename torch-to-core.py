import coremltools as ct
import torchvision
import torch

#in order to use this script python 3.11 + torch 2.7.0 needed

model = torchvision.models.resnet18(weights=None)


#weights being loaded into the CPU
model.fc = torch.nn.Linear(model.fc.in_features, 7)
model.load_state_dict(torch.load("mag7_resnet18.pth", map_location="cpu"))
model.eval()


class ExportModel(torch.nn.Module):
    """Wraps the model so normalization and softmax are part of the exported Core ML model"""
    def __init__(self, model):
        super().__init__()
        self.model = model
        # same mean/std as transfer.py, shape (1, 3, 1, 1) applies one value to each color channel
        self.register_buffer("mean", torch.tensor([0.485, 0.456, 0.406]).view(1, 3, 1, 1))
        self.register_buffer("std", torch.tensor([0.229, 0.224, 0.225]).view(1, 3, 1, 1))

    def forward(self, x):
        x = (x - self.mean) / self.std
        return torch.softmax(self.model(x), dim=1) # raw scores -> probabilities


export_model = ExportModel(model).eval()

#tracing model with example data
example_input = torch.rand(1, 3, 224, 224)
traced_model = torch.jit.trace(export_model, example_input)


# alphabetical order matches how ImageFolder sorted the mag7/ subfolders during training
classes = ["Amazon", "Apple", "Google", "Meta", "Microsoft", "Nvidia", "Tesla"]

model_from_trace = ct.convert(
    traced_model,
    inputs=[ct.ImageType(name="image", shape=example_input.shape, scale=1/255.0)],
    classifier_config=ct.ClassifierConfig(classes),
)

model_from_trace.save("mag7.mlpackage")
